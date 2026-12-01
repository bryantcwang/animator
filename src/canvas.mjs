// The canvas animation loop. The renderer is kept out of Lustre's virtual DOM:
// Gleam computes the full curve of every path once (whenever the code or
// `shape_slider` changes) and pushes it here via `setDrawing`. A single
// requestAnimationFrame loop owns the clock and, each frame, reveals a growing
// prefix of the precomputed points straight to the 2D context. So per frame
// there is no geometry work and no vdom diffing — just canvas strokes — which
// is what lets many paths animate at high frames per second.
//
// Values cross the Gleam/JS boundary directly — no JSON: a Gleam record arrives
// as an object with named fields, and a Gleam list is iterable.


let canvas = null;
let ctx = null;
// { paths: [{ pts: Float64Array [x0,y0,...], thickness, color, start, end }] }
let drawing = null;
let rate = 1; // a multiple of normal speed; negative plays the drawing backward
let clock = 0; // the drawing's time, in tenths of a second, in [0, endClock]
let lastTs = 0;
let running = false;
let framesWithoutCanvas = 0;

// Zoom works for every drawing (wheel + buttons). Left-drag is either orbit
// (3D/4D), pan (2D r-neighborhoods), or near-pan (3D/4D: pan only near the
// ball, otherwise orbit). Shift+drag forces orbit in pan / near-pan modes.
let viewZoom = 1;
let zoomEnabled = true;
let dragMode = "none"; // "none" | "orbit" | "pan" | "near-pan"
let onOrbit = null;
let onPan = null;
let onPick = null;
let dragging = false;
let activeDrag = null; // "orbit" | "pan"
let lastPointerX = 0;
let lastPointerY = 0;
let pointerDownX = 0;
let pointerDownY = 0;
let dragDistance = 0;
let orbitRaf = 0;
let pendingOrbitDx = 0;
let pendingOrbitDy = 0;
let pendingPanDx = 0;
let pendingPanDy = 0;
let listenersBound = false;
// Hit target for near-pan / grab affordance (drawing world coords, already
// projected for 3D/4D). Null when unused.
let panHit = null; // { x, y, r, dim, yaw, pitch }
// Discrete lattice for click-to-select center. Null when unused.
let latticePick = null; // { n, step, dim, yaw, pitch }
const CLICK_PX = 8;

const TENTHS_PER_SECOND = 10;
// How many frames (about 10 seconds' worth) to wait for the canvas to appear
// before reporting that it hasn't.
const MAX_FRAMES_WITHOUT_CANVAS = 600;

// Replace the drawing being animated. `pathList` is the List(RenderPath) built
// by render.gleam; each path's points are packed into a flat Float64Array so
// the per-frame draw loop touches only contiguous numbers.
export function setDrawing(pathList) {
  const paths = [];
  for (const p of pathList) {
    const flat = [];
    for (const q of p.points) flat.push(q.x, q.y);
    paths.push({
      pts: new Float64Array(flat),
      thickness: p.thickness,
      color: p.color,
      start: p.start,
      end: p.end,
    });
  }
  // Keep the current clock across drawing swaps: dragging the shape slider on an
  // already-finished drawing shows the new shape complete, rather than restarting.
  // `endClock` is the moment the last path finishes drawing, past which the frame
  // loop holds time still (see frame).
  drawing = { paths, endClock: drawingEndClock(paths) };
  if (!running) {
    running = true;
    lastTs = performance.now();
    requestAnimationFrame(frame);
  }
}

// The clock at which every path has fully drawn — the largest per-path finish
// time (u = 1). A path finishes at its `end` time, or right at `start` when it
// has no positive duration (end ≤ start, an instant path). An empty drawing
// has nothing to finish, so time runs on unbounded (Infinity).
function drawingEndClock(paths) {
  let end = Infinity;
  for (const p of paths) {
    const finish = Math.max(p.start, p.end);
    end = end === Infinity ? finish : Math.max(end, finish);
  }
  return end;
}

export function setSpeed(r) {
  rate = r;
}

// Jump the animation back to the start (empty canvas).
export function resetClock() {
  clock = 0;
}

function frame(ts) {
  // Cap dt so a backgrounded/paused tab can't jump the clock far ahead.
  const dt = Math.min((ts - lastTs) / 1000, 0.1);
  lastTs = ts;
  // The clock runs forward, each path drawing in over its window and then
  // staying; there is no loop back to an empty canvas. It is bounded at both
  // ends: reverse rewinds only as far as the start (0), and forward stops the
  // instant the last path has fully drawn (endClock), so time never runs on past
  // a finished drawing.
  clock += dt * rate * TENTHS_PER_SECOND;
  clock = clamp(clock, 0, drawing.endClock);
  render();
  requestAnimationFrame(frame);
}

// Match the backing store to the element's CSS size (× device pixel ratio) so
// the drawing stays crisp; only touched when the size actually changes.
function ensureSize() {
  const dpr = window.devicePixelRatio || 1;
  const w = Math.round(canvas.clientWidth * dpr);
  const h = Math.round(canvas.clientHeight * dpr);
  if (w > 0 && h > 0 && (canvas.width !== w || canvas.height !== h)) {
    canvas.width = w;
    canvas.height = h;
  }
}

// Find the page's canvas, which Lustre can add to the page after the first drawing
// arrives. Returns whether it is there.
function findCanvas() {
  const el = document.getElementById("animation-canvas");
  if (!el) {
    framesWithoutCanvas += 1;
    if (framesWithoutCanvas === MAX_FRAMES_WITHOUT_CANVAS) {
      console.error('The page has no <canvas id="animation-canvas"> element to draw on.');
    }
    return false;
  }
  if (el !== canvas) {
    canvas = el;
    ctx = canvas.getContext("2d");
    bindViewListeners(canvas);
  }
  return true;
}

export function setZoomEnabled(enabled) {
  zoomEnabled = enabled !== false;
}

export function setOrbitEnabled(enabled) {
  setDragMode(enabled ? "orbit" : "none");
}

/** @param {"none"|"orbit"|"pan"|"near-pan"} mode */
export function setDragMode(mode) {
  dragMode =
    mode === "orbit" || mode === "pan" || mode === "near-pan" ? mode : "none";
  if (canvas) {
    canvas.style.cursor = dragMode !== "none" ? (dragging ? "grabbing" : "grab") : "";
  }
  if (dragMode === "none") {
    dragging = false;
    activeDrag = null;
    pendingOrbitDx = 0;
    pendingOrbitDy = 0;
    pendingPanDx = 0;
    pendingPanDy = 0;
  }
}

/**
 * Tell the canvas where the movable neighborhood is (ambient coords).
 * For 3D/4D, pass full center + yaw/pitch degrees + dim so hit-tests and
 * screen→ambient pan match the projected ball. Pass r <= 0 to clear.
 */
export function setPanHit(x, y, z, w, r, dim, yaw, pitch) {
  if (!(r > 0)) {
    panHit = null;
    return;
  }
  panHit = {
    x: Number(x) || 0,
    y: Number(y) || 0,
    z: Number(z) || 0,
    w: Number(w) || 0,
    r: Number(r) || 0,
    dim: Number(dim) || 2,
    yaw: Number(yaw) || 0,
    pitch: Number(pitch) || 0,
  };
}

/**
 * Enable click-to-pick on a discrete lattice (n×…×n, step, origin-centered).
 * Pass n <= 0 to clear. dim/yaw/pitch match setPanHit for 3D/4D projection.
 */
export function setLatticePick(n, step, dim, yaw, pitch) {
  if (!(n > 0) || !(step > 0)) {
    latticePick = null;
    return;
  }
  latticePick = {
    n: Math.floor(Number(n)) || 0,
    step: Math.floor(Number(step)) || 0,
    dim: Number(dim) || 2,
    yaw: Number(yaw) || 0,
    pitch: Number(pitch) || 0,
  };
}

/** @deprecated use setOrbitEnabled; kept so older builds don't break mid-reload */
export function setViewControlsEnabled(enabled) {
  setOrbitEnabled(enabled);
}

export function mountViewControls(orbitCb, panCb, pickCb) {
  onOrbit = orbitCb;
  onPan = typeof panCb === "function" ? panCb : null;
  onPick = typeof pickCb === "function" ? pickCb : null;
  if (canvas) bindViewListeners(canvas);
}

export function zoomBy(factor) {
  viewZoom = clamp(viewZoom * factor, 0.35, 4);
  if (drawing) render();
  return viewZoom;
}

export function setViewZoom(z) {
  viewZoom = clamp(z, 0.35, 4);
  if (drawing) render();
  return viewZoom;
}

export function getViewZoom() {
  return viewZoom;
}

export function resetViewZoom() {
  return setViewZoom(1);
}

function bindViewListeners(el) {
  if (listenersBound || !el) return;
  listenersBound = true;
  el.addEventListener("pointerdown", onPointerDown);
  window.addEventListener("pointermove", onPointerMove);
  window.addEventListener("pointerup", onPointerUp);
  window.addEventListener("pointercancel", onPointerUp);
  el.addEventListener("wheel", onWheel, { passive: false });
}

function onPointerDown(e) {
  if (e.button !== 0) return;
  // Discrete lattice: allow click-to-pick even when dragMode is none.
  if (dragMode === "none" && !latticePick) return;
  if (dragMode === "orbit") {
    activeDrag = "orbit";
  } else if (dragMode === "pan") {
    // 2D r-neighborhoods: drag moves the ball (Shift unused).
    activeDrag = "pan";
  } else if (dragMode === "near-pan") {
    // 3D/4D: grab near the ball to move it; drag elsewhere (or Shift) to orbit.
    activeDrag = !e.shiftKey && pointerNearPanHit(e) ? "pan" : "orbit";
  } else if (latticePick) {
    activeDrag = null;
  } else {
    activeDrag = "orbit";
  }
  dragging = true;
  dragDistance = 0;
  pointerDownX = e.clientX;
  pointerDownY = e.clientY;
  lastPointerX = e.clientX;
  lastPointerY = e.clientY;
  if (canvas) canvas.style.cursor = activeDrag ? "grabbing" : "pointer";
  try {
    canvas.setPointerCapture(e.pointerId);
  } catch (_) {}
  e.preventDefault();
}

/** Screen → drawing world coords (matches the canvas render transform). */
function pointerWorld(e) {
  if (!canvas) return { x: 0, y: 0 };
  const rect = canvas.getBoundingClientRect();
  const cssW = Math.max(1e-6, rect.width);
  const cssH = Math.max(1e-6, rect.height);
  const x = ((e.clientX - rect.left) / cssW - 0.5) * (1000 / viewZoom);
  const y = ((e.clientY - rect.top) / cssH - 0.5) * (1000 / viewZoom);
  return { x, y };
}

// Cosine table matching topology.gleam unit_cos (32 samples, ×1000).
const UNIT_COS = [
  1000, 981, 924, 831, 707, 556, 383, 195, 0, -195, -383, -556, -707, -831,
  -924, -981, -1000, -981, -924, -831, -707, -556, -383, -195, 0, 195, 383,
  556, 707, 831, 924, 981,
];

function angleIndex(degrees) {
  const d = ((degrees % 360) + 360) % 360;
  return Math.floor((d * 32) / 360);
}

function unitCos(k) {
  return UNIT_COS[((k % 32) + 32) % 32];
}

function unitSin(k) {
  return unitCos(k + 24);
}

/** Project an ambient point the same way topology p3 / p4 do. */
function projectAmbient(dim, x, y, z, w, yawDeg, pitchDeg) {
  const yk = angleIndex(yawDeg);
  const pk = angleIndex(pitchDeg);
  const cy = unitCos(yk);
  const sy = unitSin(yk);
  const cp = unitCos(pk);
  const sp = unitSin(pk);
  if (dim >= 4) {
    const x1 = (x * cy + w * sy) / 1000;
    const w1 = (-x * sy + w * cy) / 1000;
    const y1 = (y * cp - w1 * sp) / 1000;
    const w2 = (y * sp + w1 * cp) / 1000;
    return { x: x1 + z / 2 + w2 / 2, y: y1 - z / 3 - w2 / 2 };
  }
  if (dim >= 3) {
    const x1 = (x * cy + z * sy) / 1000;
    const z1 = (-x * sy + z * cy) / 1000;
    const y2 = (y * cp - z1 * sp) / 1000;
    const z2 = (y * sp + z1 * cp) / 1000;
    return { x: x1 + z2 / 2, y: y2 - z2 / 3 };
  }
  return { x, y };
}

/**
 * Map a screen-world delta to ambient motion in the view plane (min-norm
 * solution of J v = d), so 3D/4D grabs follow the pointer instead of sliding
 * only in xy.
 */
function screenDeltaToAmbient(dsx, dsy, hit) {
  const dim = hit.dim;
  if (dim < 3) return { dx: dsx, dy: dsy, dz: 0, dw: 0 };
  const eps = 4;
  const { x, y, z, w, yaw, pitch } = hit;
  const p0 = projectAmbient(dim, x, y, z, w, yaw, pitch);
  const cols = [];
  const pushCol = (px, py, pz, pw) => {
    const p = projectAmbient(dim, px, py, pz, pw, yaw, pitch);
    cols.push([(p.x - p0.x) / eps, (p.y - p0.y) / eps]);
  };
  pushCol(x + eps, y, z, w);
  pushCol(x, y + eps, z, w);
  pushCol(x, y, z + eps, w);
  if (dim >= 4) pushCol(x, y, z, w + eps);
  // v = J^T (J J^T)^{-1} d  (Moore-Penrose for fat J)
  const n = cols.length;
  let a00 = 0;
  let a01 = 0;
  let a11 = 0;
  for (let i = 0; i < n; i++) {
    a00 += cols[i][0] * cols[i][0];
    a01 += cols[i][0] * cols[i][1];
    a11 += cols[i][1] * cols[i][1];
  }
  const det = a00 * a11 - a01 * a01;
  if (Math.abs(det) < 1e-9) return { dx: dsx, dy: dsy, dz: 0, dw: 0 };
  const inv00 = a11 / det;
  const inv01 = -a01 / det;
  const inv11 = a00 / det;
  const tx = inv00 * dsx + inv01 * dsy;
  const ty = inv01 * dsx + inv11 * dsy;
  const v = [0, 0, 0, 0];
  for (let i = 0; i < n; i++) {
    v[i] = cols[i][0] * tx + cols[i][1] * ty;
  }
  return { dx: v[0], dy: v[1], dz: v[2], dw: dim >= 4 ? v[3] : 0 };
}

function pointerNearPanHit(e) {
  if (!panHit) return false;
  const world = pointerWorld(e);
  const proj = projectAmbient(
    panHit.dim,
    panHit.x,
    panHit.y,
    panHit.z,
    panHit.w,
    panHit.yaw,
    panHit.pitch,
  );
  // Generous grab: ball radius plus a small pad so the center mark is easy.
  const grab = Math.max(panHit.r * 1.1 + 28, 48);
  const dx = world.x - proj.x;
  const dy = world.y - proj.y;
  return dx * dx + dy * dy <= grab * grab;
}

/** Nearest discrete lattice point to a click (by projected screen distance). */
function nearestLatticePoint(worldX, worldY) {
  if (!latticePick) return null;
  const { n, step, dim, yaw, pitch } = latticePick;
  if (n <= 0 || step <= 0) return null;
  const x0 = -((n - 1) * step) / 2;
  let best = null;
  let bestD = Infinity;
  const total =
    dim >= 4 ? n * n * n * n : dim >= 3 ? n * n * n : n * n;
  for (let i = 0; i < total; i++) {
    let gx = 0;
    let gy = 0;
    let gz = 0;
    let gw = 0;
    if (dim >= 4) {
      gx = i % n;
      gy = Math.floor(i / n) % n;
      gz = Math.floor(i / (n * n)) % n;
      gw = Math.floor(i / (n * n * n));
    } else if (dim >= 3) {
      gx = i % n;
      gy = Math.floor(i / n) % n;
      gz = Math.floor(i / (n * n));
    } else {
      gx = i % n;
      gy = Math.floor(i / n);
    }
    const ax = x0 + gx * step;
    const ay = x0 + gy * step;
    const az = dim >= 3 ? x0 + gz * step : 0;
    const aw = dim >= 4 ? x0 + gw * step : 0;
    const proj = projectAmbient(dim, ax, ay, az, aw, yaw, pitch);
    const dx = proj.x - worldX;
    const dy = proj.y - worldY;
    const d2 = dx * dx + dy * dy;
    if (d2 < bestD) {
      bestD = d2;
      best = { x: ax, y: ay, z: az, w: aw };
    }
  }
  // Accept clicks near a point (about half a lattice step in drawing coords).
  const thresh = Math.max(step * 0.55, 28);
  if (!best || bestD > thresh * thresh) return null;
  return best;
}

function onPointerMove(e) {
  if (!dragging) return;
  const dx = e.clientX - lastPointerX;
  const dy = e.clientY - lastPointerY;
  dragDistance += Math.abs(dx) + Math.abs(dy);
  lastPointerX = e.clientX;
  lastPointerY = e.clientY;
  if (!activeDrag) return;
  if (activeDrag === "pan") {
    pendingPanDx += dx;
    pendingPanDy += dy;
  } else {
    pendingOrbitDx += dx;
    pendingOrbitDy += dy;
  }
  if (!orbitRaf) {
    orbitRaf = requestAnimationFrame(flushDrag);
  }
}

function flushDrag() {
  orbitRaf = 0;
  const odx = pendingOrbitDx;
  const ody = pendingOrbitDy;
  pendingOrbitDx = 0;
  pendingOrbitDy = 0;
  if ((odx !== 0 || ody !== 0) && typeof onOrbit === "function") {
    onOrbit(odx, ody);
  }
  const pdx = pendingPanDx;
  const pdy = pendingPanDy;
  pendingPanDx = 0;
  pendingPanDy = 0;
  if ((pdx !== 0 || pdy !== 0) && typeof onPan === "function") {
    // Convert screen pixels → drawing world coords (see render transform).
    const w = canvas ? canvas.width : 1000;
    const s = Math.max(1e-6, (w / 1000) * viewZoom);
    const dsx = pdx / s;
    const dsy = pdy / s;
    if (panHit && panHit.dim >= 3) {
      const amb = screenDeltaToAmbient(dsx, dsy, panHit);
      onPan(amb.dx, amb.dy, amb.dz, amb.dw);
    } else {
      onPan(dsx, dsy, 0, 0);
    }
  }
}

function onPointerUp(e) {
  if (!dragging) return;
  const wasClick = dragDistance <= CLICK_PX;
  const priorDrag = activeDrag;
  dragging = false;
  activeDrag = null;
  if (canvas) {
    canvas.style.cursor =
      dragMode !== "none" || latticePick
        ? dragMode !== "none"
          ? "grab"
          : "pointer"
        : "";
    try {
      canvas.releasePointerCapture(e.pointerId);
    } catch (_) {}
  }
  // Click on a discrete lattice point → that point becomes the center.
  if (wasClick && latticePick && typeof onPick === "function") {
    pendingPanDx = 0;
    pendingPanDy = 0;
    pendingOrbitDx = 0;
    pendingOrbitDy = 0;
    const world = pointerWorld(e);
    const hit = nearestLatticePoint(world.x, world.y);
    if (hit) {
      onPick(hit.x, hit.y, hit.z, hit.w);
      return;
    }
  }
  if (
    priorDrag &&
    (pendingOrbitDx !== 0 ||
      pendingOrbitDy !== 0 ||
      pendingPanDx !== 0 ||
      pendingPanDy !== 0)
  ) {
    flushDrag();
  }
}

function onWheel(e) {
  if (!zoomEnabled) return;
  e.preventDefault();
  // Trackpad two-finger scroll and pinch-zoom (ctrlKey) both adjust zoom.
  const dy = e.deltaY;
  const factor = dy > 0 ? 0.92 : dy < 0 ? 1.08 : 1;
  if (factor !== 1) zoomBy(factor);
}

function render() {
  if (!findCanvas()) return;
  ensureSize();
  const w = canvas.width;
  const h = canvas.height;
  ctx.setTransform(1, 0, 0, 1, 0, 0);
  ctx.clearRect(0, 0, w, h);
  // Draw functions work in a 0..1000 world centred on the origin: scale it to
  // fill the canvas and translate (0, 0) to the middle, so positive coordinates
  // run toward the bottom-right corner. viewZoom lets trackpad/buttons zoom.
  const s = (w / 1000) * viewZoom;
  ctx.setTransform(s, 0, 0, (h / 1000) * viewZoom, w / 2, h / 2);
  ctx.lineCap = "round";
  ctx.lineJoin = "round";
  for (const p of drawing.paths) {
    // Each path is revealed by a parameter u ∈ [0, 1] that advances at a steady
    // rate. A path is complete once u reaches 1.
    const u = penU(p);
    // `u` clamps to 0 both before a path starts and at the very instant it
    // does, so it can't tell "not yet" from "just begun". Gate on the start
    // time instead, so a just-begun path is shown at rest at u = 0
    // rather than staying hidden until the clock advances.
    if (clock >= p.start) {
      drawUpToU(p, u);
    }
  }
}

// How much of a path is revealed now: its parameter u ∈ [0, 1], advancing
// linearly from its start time to its end time — 0 before it starts, 1 once
// done. A path with no positive duration (end ≤ start) appears complete the
// moment it starts.
function penU(p) {
  const duration = p.end - p.start;
  if (duration <= 0) return clock >= p.start ? 1 : 0;
  const u = (clock - p.start) / duration;
  return u < 0 ? 0 : u > 1 ? 1 : u;
}

function clamp(x, lo, hi) {
  return x < lo ? lo : x > hi ? hi : x;
}

// Stroke the first `u` fraction of a path's polyline, interpolating the final
// partial segment so the curve reveals smoothly rather than a vertex at a time.
function drawUpToU(p, u) {
  const pts = p.pts;
  const count = pts.length / 2;
  if (count < 2) return;
  const segs = count - 1;
  const f = u * segs;
  const k = Math.min(segs, Math.floor(f));
  ctx.beginPath();
  ctx.moveTo(pts[0], pts[1]);
  for (let i = 1; i <= k; i++) ctx.lineTo(pts[2 * i], pts[2 * i + 1]);
  const frac = f - k;
  if (k < segs && frac > 0) {
    const ax = pts[2 * k];
    const ay = pts[2 * k + 1];
    const bx = pts[2 * k + 2];
    const by = pts[2 * k + 3];
    ctx.lineTo(ax + (bx - ax) * frac, ay + (by - ay) * frac);
  }
  ctx.lineWidth = p.thickness;
  ctx.strokeStyle = p.color;
  ctx.stroke();
}

