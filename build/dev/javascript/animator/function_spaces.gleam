//// Function-space visualizations: uniform vs pointwise convergence,
//// equicontinuity, uniform continuity, and Arzelà–Ascoli.
//// Reuses topology dimensions / orbit injection; Point/Line/Path unchanged.

import gleam/list
import gleam/option.{type Option, None, Some}
import topology.{type Dimension, Dim2, Dim3, Dim4}

/// Sentinel value for the drawing dropdown's function-spaces entry.
pub const drawing_option = "function_spaces"

/// One legend row.
pub type LegendEntry {
  LegendEntry(symbol: String, meaning: String)
}

/// One function-space concept in the picker.
pub type Concept {
  Concept(
    name: String,
    title: String,
    slider_label: String,
    case_label: String,
    blurb: String,
    legend: List(LegendEntry),
    source_2d: String,
    source_3d: String,
    source_4d: String,
  )
}

/// Built-in function-space drawings, in picker order.
pub const concepts = [
  Concept(
    "fs_pointwise_uniform",
    "Pointwise vs uniform",
    "pointwise / uniform",
    "spike width",
    "fₙ → f pointwise: for each fixed x, fₙ(x) → f(x). Uniform: ‖fₙ − f‖_∞ → 0 — the whole graph sits in an ε-tube around f. Switch modes; case controls the spike that breaks uniformity.",
    [
      LegendEntry("f", "limit function"),
      LegendEntry("fₙ", "approximating functions"),
      LegendEntry("ε", "uniform tube (uniform mode)"),
    ],
    pw_unif_2d,
    pw_unif_3d,
    pw_unif_4d,
  ),
  Concept(
    "fs_equicontinuity",
    "Equicontinuity",
    "equicontinuous",
    "which x₀",
    "Family F is equicontinuous at x₀ if one δ(ε) works for every f ∈ F: |x − x₀| < δ ⇒ |f(x) − f(x₀)| < ε. Switch to 'fails' to add a spike that leaves f(x₀)±ε inside the same δ-window — that arc is red. Case moves x₀; green = stays in bound, red = breaks equicontinuity.",
    [
      LegendEntry("x₀", "sample point"),
      LegendEntry("F", "family of graphs"),
      LegendEntry("δ", "common window around x₀"),
      LegendEntry("ε", "vertical allowance about f(x₀)"),
      LegendEntry("red", "where |f(x)−f(x₀)| ≥ ε inside δ"),
    ],
    equi_2d,
    equi_3d,
    equi_4d,
  ),
  Concept(
    "fs_uniform_cont",
    "Uniform continuity",
    "ε height",
    "anchor point",
    "f is uniformly continuous if one δ(ε) works at every x — not just at a single a. The same δ-window is drawn at several sample points; each local ε-box must contain the graph over that window.",
    [
      LegendEntry("f", "continuous function"),
      LegendEntry("ε", "output tolerance"),
      LegendEntry("δ", "one input window for all x"),
    ],
    ucont_2d,
    ucont_3d,
    ucont_4d,
  ),
  Concept(
    "fs_arzela_ascoli",
    "Arzelà–Ascoli",
    "modulus tightness",
    "bound M",
    "Arzelà–Ascoli: a pointwise-bounded and equicontinuous family in C(X) is relatively compact. Horizontal lines are the bound ±M; tightening the modulus packs the graphs into a compact K ⊂ C(X).",
    [
      LegendEntry("F", "bounded equicontinuous family"),
      LegendEntry("M", "pointwise bound"),
      LegendEntry("K", "relatively compact in C(X)"),
    ],
    aa_2d,
    aa_3d,
    aa_4d,
  ),
]

/// Source with case_param sentinel; live case is injected at eval time.
pub fn source_for(concept: Concept, dim: Dimension, _case_val: Int) -> String {
  euclid_source(concept, dim)
}

fn euclid_source(concept: Concept, dim: Dimension) -> String {
  case dim {
    Dim2 -> concept.source_2d
    Dim3 -> concept.source_3d
    Dim4 -> concept.source_4d
  }
}

pub fn library_entries() -> List(#(String, String)) {
  list.map(concepts, fn(c) { #(c.name, source_for(c, Dim2, 40)) })
}

pub fn find(name: String) -> Option(Concept) {
  case list.find(concepts, fn(c) { c.name == name }) {
    Ok(c) -> Some(c)
    Error(Nil) -> None
  }
}

pub fn is_concept(name: String) -> Bool {
  case find(name) {
    Some(_) -> True
    None -> False
  }
}

pub fn default_concept() -> Concept {
  case concepts {
    [c, ..] -> c
    [] ->
      Concept(
        "fs_equicontinuity",
        "Equicontinuity",
        "ε modulus",
        "family size",
        "",
        [],
        equi_2d,
        equi_3d,
        equi_4d,
      )
  }
}

/// Primary shape control — binary where the idea is on/off.
pub fn shape_control(concept: Concept) -> topology.ShapeControl {
  case concept.name {
    "fs_pointwise_uniform" ->
      topology.Binary("pointwise", "uniform")
    "fs_equicontinuity" ->
      topology.Binary("equicontinuous", "fails")
    _ -> topology.Continuous(concept.slider_label)
  }
}

pub fn uses_switch(concept: Concept) -> Bool {
  case shape_control(concept) {
    topology.Binary(_, _) -> True
    topology.Continuous(_) -> False
  }
}

// ── Shared geom (orbit-aware; same yaw/pitch sentinels as topology) ───────────

const geom = "
fn view_yaw() -> Int { 0 }

fn view_pitch() -> Int { 0 }

fn unit_cos(k: Int) -> Int {
  let i = k % 32
  case i {
    0 -> 1000
    1 -> 981
    2 -> 924
    3 -> 831
    4 -> 707
    5 -> 556
    6 -> 383
    7 -> 195
    8 -> 0
    9 -> 0 - 195
    10 -> 0 - 383
    11 -> 0 - 556
    12 -> 0 - 707
    13 -> 0 - 831
    14 -> 0 - 924
    15 -> 0 - 981
    16 -> 0 - 1000
    17 -> 0 - 981
    18 -> 0 - 924
    19 -> 0 - 831
    20 -> 0 - 707
    21 -> 0 - 556
    22 -> 0 - 383
    23 -> 0 - 195
    24 -> 0
    25 -> 195
    26 -> 383
    27 -> 556
    28 -> 707
    29 -> 831
    30 -> 924
    _ -> 981
  }
}

fn unit_sin(k: Int) -> Int {
  unit_cos(k + 24)
}

fn cos_r(r: Int, i: Int, n: Int) -> Int {
  r * unit_cos({ i % n } * 32 / n) / 1000
}

fn sin_r(r: Int, i: Int, n: Int) -> Int {
  r * unit_sin({ i % n } * 32 / n) / 1000
}

fn p3(x: Int, y: Int, z: Int) -> Point {
  let yk = view_yaw()
  let pk = view_pitch()
  let cy = unit_cos(yk)
  let sy = unit_sin(yk)
  let cp = unit_cos(pk)
  let sp = unit_sin(pk)
  let x1 = { x * cy + z * sy } / 1000
  let z1 = { 0 - x * sy + z * cy } / 1000
  let y2 = { y * cp - z1 * sp } / 1000
  let z2 = { y * sp + z1 * cp } / 1000
  Point(x1 + z2 / 2, y2 - z2 / 3)
}

fn p4(x: Int, y: Int, z: Int, w: Int) -> Point {
  let yk = view_yaw()
  let pk = view_pitch()
  let cy = unit_cos(yk)
  let sy = unit_sin(yk)
  let cp = unit_cos(pk)
  let sp = unit_sin(pk)
  let x1 = { x * cy + w * sy } / 1000
  let w1 = { 0 - x * sy + w * cy } / 1000
  let y1 = { y * cp - w1 * sp } / 1000
  let w2 = { y * sp + w1 * cp } / 1000
  Point(x1 + z / 2 + w2 / 2, y1 - z / 3 - w2 / 2)
}

fn seg(a: Point, b: Point, t: Int, thick: Int) -> Path {
  Path(Line(a, b), t, t + 2, thick)
}

fn square_frame(s: Int, t: Int) -> List(Path) {
  let a = Point(0 - s, 0 - s)
  let b = Point(s, 0 - s)
  let c = Point(s, s)
  let d = Point(0 - s, s)
  [seg(a, b, t, 1), seg(b, c, t, 1), seg(c, d, t, 1), seg(d, a, t, 1)]
}

fn cube_frame(s: Int, t: Int) -> List(Path) {
  [
    seg(p3(0 - s, 0 - s, 0 - s), p3(0 - s, 0 - s, s), t, 1),
    seg(p3(0 - s, 0 - s, 0 - s), p3(0 - s, s, 0 - s), t, 1),
    seg(p3(0 - s, 0 - s, 0 - s), p3(s, 0 - s, 0 - s), t, 1),
    seg(p3(0 - s, 0 - s, s), p3(0 - s, s, s), t, 1),
    seg(p3(0 - s, 0 - s, s), p3(s, 0 - s, s), t, 1),
    seg(p3(0 - s, s, 0 - s), p3(0 - s, s, s), t, 1),
    seg(p3(0 - s, s, 0 - s), p3(s, s, 0 - s), t, 1),
    seg(p3(s, 0 - s, 0 - s), p3(s, 0 - s, s), t, 1),
    seg(p3(s, 0 - s, 0 - s), p3(s, s, 0 - s), t, 1),
    seg(p3(0 - s, s, s), p3(s, s, s), t, 1),
    seg(p3(s, 0 - s, s), p3(s, s, s), t, 1),
    seg(p3(s, s, 0 - s), p3(s, s, s), t, 1),
  ]
}

fn tesseract_frame(s: Int, t: Int) -> List(Path) {
  let w0 = 0 - s
  let w1 = s
  list.flatten([
    cube_slice(s, w0, t, 1),
    cube_slice(s, w1, t, 7),
    [
      seg(p4(0 - s, 0 - s, 0 - s, w0), p4(0 - s, 0 - s, 0 - s, w1), t, 5),
      seg(p4(s, 0 - s, 0 - s, w0), p4(s, 0 - s, 0 - s, w1), t, 5),
      seg(p4(0 - s, s, 0 - s, w0), p4(0 - s, s, 0 - s, w1), t, 5),
      seg(p4(s, s, 0 - s, w0), p4(s, s, 0 - s, w1), t, 5),
    ],
  ])
}

fn cube_slice(s: Int, w: Int, t: Int, thick: Int) -> List(Path) {
  [
    seg(p4(0 - s, 0 - s, 0 - s, w), p4(0 - s, 0 - s, s, w), t, thick),
    seg(p4(0 - s, 0 - s, 0 - s, w), p4(0 - s, s, 0 - s, w), t, thick),
    seg(p4(0 - s, 0 - s, 0 - s, w), p4(s, 0 - s, 0 - s, w), t, thick),
    seg(p4(0 - s, 0 - s, s, w), p4(0 - s, s, s, w), t, thick),
    seg(p4(0 - s, 0 - s, s, w), p4(s, 0 - s, s, w), t, thick),
    seg(p4(0 - s, s, 0 - s, w), p4(0 - s, s, s, w), t, thick),
    seg(p4(0 - s, s, 0 - s, w), p4(s, s, 0 - s, w), t, thick),
    seg(p4(s, 0 - s, 0 - s, w), p4(s, 0 - s, s, w), t, thick),
    seg(p4(s, 0 - s, 0 - s, w), p4(s, s, 0 - s, w), t, thick),
    seg(p4(0 - s, s, s, w), p4(s, s, s, w), t, thick),
    seg(p4(s, 0 - s, s, w), p4(s, s, s, w), t, thick),
    seg(p4(s, s, 0 - s, w), p4(s, s, s, w), t, thick),
  ]
}

fn axis(t: Int) -> List(Path) {
  [
    seg(Point(-400, 0), Point(400, 0), t, 1),
    seg(Point(0, -400), Point(0, 400), t, 1),
  ]
}

fn glyph_f(p: Point, s: Int, t: Int) -> List(Path) {
  [
    seg(Point(p.x, p.y + s), Point(p.x, p.y - s), t, 3),
    seg(Point(p.x, p.y - s), Point(p.x + s, p.y - s), t, 3),
    seg(Point(p.x, p.y), Point(p.x + s * 2 / 3, p.y), t, 3),
  ]
}

fn glyph_e(p: Point, s: Int, t: Int) -> List(Path) {
  [
    seg(Point(p.x + s, p.y - s), Point(p.x, p.y - s), t, 3),
    seg(Point(p.x, p.y - s), Point(p.x, p.y + s), t, 3),
    seg(Point(p.x, p.y + s), Point(p.x + s, p.y + s), t, 3),
    seg(Point(p.x, p.y), Point(p.x + s * 2 / 3, p.y), t, 3),
  ]
}

fn glyph_k(p: Point, s: Int, t: Int) -> List(Path) {
  [
    seg(Point(p.x, p.y - s), Point(p.x, p.y + s), t, 3),
    seg(Point(p.x, p.y), Point(p.x + s, p.y - s), t, 3),
    seg(Point(p.x, p.y), Point(p.x + s, p.y + s), t, 3),
  ]
}

fn glyph_m(p: Point, s: Int, t: Int) -> List(Path) {
  [
    seg(Point(p.x, p.y + s), Point(p.x, p.y - s), t, 3),
    seg(Point(p.x, p.y - s), Point(p.x + s / 2, p.y), t, 3),
    seg(Point(p.x + s / 2, p.y), Point(p.x + s, p.y - s), t, 3),
    seg(Point(p.x + s, p.y - s), Point(p.x + s, p.y + s), t, 3),
  ]
}

fn wave_y(x: Int, amp: Int, phase: Int) -> Int {
  amp * unit_cos({ x / 40 + phase } % 32) / 1000
}

fn graph_wave(xmin: Int, xmax: Int, step: Int, amp: Int, phase: Int, t0: Int, thick: Int) -> List(Path) {
  case xmin >= xmax {
    True -> []
    False -> {
      let a = Point(xmin, wave_y(xmin, amp, phase))
      let b = Point(xmin + step, wave_y(xmin + step, amp, phase))
      [seg(a, b, t0 + xmin / 30, thick), ..graph_wave(xmin + step, xmax, step, amp, phase, t0, thick)]
    }
  }
}

fn graph_wave3(xmin: Int, xmax: Int, step: Int, amp: Int, phase: Int, z: Int, t0: Int, thick: Int) -> List(Path) {
  case xmin >= xmax {
    True -> []
    False -> {
      let a = p3(xmin, wave_y(xmin, amp, phase), z)
      let b = p3(xmin + step, wave_y(xmin + step, amp, phase), z)
      [seg(a, b, t0 + xmin / 30, thick), ..graph_wave3(xmin + step, xmax, step, amp, phase, z, t0, thick)]
    }
  }
}

fn graph_wave4(xmin: Int, xmax: Int, step: Int, amp: Int, phase: Int, w: Int, t0: Int, thick: Int) -> List(Path) {
  case xmin >= xmax {
    True -> []
    False -> {
      let a = p4(xmin, wave_y(xmin, amp, phase), 0, w)
      let b = p4(xmin + step, wave_y(xmin + step, amp, phase), 0, w)
      [seg(a, b, t0 + xmin / 30, thick), ..graph_wave4(xmin + step, xmax, step, amp, phase, w, t0, thick)]
    }
  }
}

/// Thick highlight clipped exactly to the δ-neighborhood (x0−δ, x0+δ).
/// Walks the family lattice and lerps endpoints onto the polyline so the
/// green arc sits on the curve and stops at the δ markers (also under orbit).
fn graph_wave_win(xmin: Int, xmax: Int, step: Int, amp: Int, phase: Int, t0: Int, thick: Int, x0: Int, delta: Int) -> List(Path) {
  case xmin >= xmax {
    True -> []
    False -> {
      let x1 = xmin + step
      let rest = graph_wave_win(x1, xmax, step, amp, phase, t0, thick, x0, delta)
      let y_l = wave_y(xmin, amp, phase)
      let y_r = wave_y(x1, amp, phase)
      list.append(clip_seg2(xmin, y_l, x1, y_r, x0, delta, t0 + xmin / 30, thick), rest)
    }
  }
}

fn graph_wave3_win(xmin: Int, xmax: Int, step: Int, amp: Int, phase: Int, z: Int, t0: Int, thick: Int, x0: Int, delta: Int) -> List(Path) {
  case xmin >= xmax {
    True -> []
    False -> {
      let x1 = xmin + step
      let rest = graph_wave3_win(x1, xmax, step, amp, phase, z, t0, thick, x0, delta)
      let y_l = wave_y(xmin, amp, phase)
      let y_r = wave_y(x1, amp, phase)
      list.append(clip_seg3(xmin, y_l, x1, y_r, z, x0, delta, t0 + xmin / 30, thick), rest)
    }
  }
}

fn graph_wave4_win(xmin: Int, xmax: Int, step: Int, amp: Int, phase: Int, w: Int, t0: Int, thick: Int, x0: Int, delta: Int) -> List(Path) {
  case xmin >= xmax {
    True -> []
    False -> {
      let x1 = xmin + step
      let rest = graph_wave4_win(x1, xmax, step, amp, phase, w, t0, thick, x0, delta)
      let y_l = wave_y(xmin, amp, phase)
      let y_r = wave_y(x1, amp, phase)
      list.append(clip_seg4(xmin, y_l, x1, y_r, w, x0, delta, t0 + xmin / 30, thick), rest)
    }
  }
}

fn imin(a: Int, b: Int) -> Int {
  case a < b {
    True -> a
    False -> b
  }
}

fn imax(a: Int, b: Int) -> Int {
  case a > b {
    True -> a
    False -> b
  }
}

fn lerp_y(x_l: Int, y_l: Int, x_r: Int, y_r: Int, x: Int) -> Int {
  let d = x_r - x_l
  case d {
    0 -> y_l
    _ -> y_l + { y_r - y_l } * { x - x_l } / d
  }
}

fn clip_seg2(x_l: Int, y_l: Int, x_r: Int, y_r: Int, x0: Int, delta: Int, t: Int, thick: Int) -> List(Path) {
  let lo = x0 - delta
  let hi = x0 + delta
  let a = imax(x_l, lo)
  let b = imin(x_r, hi)
  case a < b {
    True -> {
      let ya = lerp_y(x_l, y_l, x_r, y_r, a)
      let yb = lerp_y(x_l, y_l, x_r, y_r, b)
      [seg(Point(a, ya), Point(b, yb), t, thick)]
    }
    False -> []
  }
}

fn clip_seg3(x_l: Int, y_l: Int, x_r: Int, y_r: Int, z: Int, x0: Int, delta: Int, t: Int, thick: Int) -> List(Path) {
  let lo = x0 - delta
  let hi = x0 + delta
  let a = imax(x_l, lo)
  let b = imin(x_r, hi)
  case a < b {
    True -> {
      let ya = lerp_y(x_l, y_l, x_r, y_r, a)
      let yb = lerp_y(x_l, y_l, x_r, y_r, b)
      [seg(p3(a, ya, z), p3(b, yb, z), t, thick)]
    }
    False -> []
  }
}

fn clip_seg4(x_l: Int, y_l: Int, x_r: Int, y_r: Int, w: Int, x0: Int, delta: Int, t: Int, thick: Int) -> List(Path) {
  let lo = x0 - delta
  let hi = x0 + delta
  let a = imax(x_l, lo)
  let b = imin(x_r, hi)
  case a < b {
    True -> {
      let ya = lerp_y(x_l, y_l, x_r, y_r, a)
      let yb = lerp_y(x_l, y_l, x_r, y_r, b)
      [seg(p4(a, ya, 0, w), p4(b, yb, 0, w), t, thick)]
    }
    False -> []
  }
}

fn tube2(xmin: Int, xmax: Int, amp: Int, phase: Int, eps: Int, t: Int) -> List(Path) {
  list.append(
    graph_wave(xmin, xmax, 40, amp + eps, phase, t, 2),
    graph_wave(xmin, xmax, 40, amp - eps, phase, t + 1, 2),
  )
}

fn delta_window(x: Int, delta: Int, t: Int) -> List(Path) {
  [
    seg(Point(x - delta, -20), Point(x - delta, 20), t, 6),
    seg(Point(x + delta, -20), Point(x + delta, 20), t, 6),
    seg(Point(x - delta, 0), Point(x + delta, 0), t, 6),
  ]
}

/// Snap down to a multiple of step (correct for negatives; x/step truncates toward 0).
fn snap_down(x: Int, step: Int) -> Int {
  case x >= 0 {
    True -> x / step * step
    False -> 0 - { 0 - x + step - 1 } / step * step
  }
}

fn mark(p: Point, t: Int) -> List(Path) {
  [
    seg(Point(p.x - 6, p.y - 6), Point(p.x + 6, p.y + 6), t, 4),
    seg(Point(p.x - 6, p.y + 6), Point(p.x + 6, p.y - 6), t, 4),
  ]
}

fn mark3(x: Int, y: Int, z: Int, t: Int) -> List(Path) {
  [
    seg(p3(x - 6, y - 6, z), p3(x + 6, y + 6, z), t, 4),
    seg(p3(x - 6, y + 6, z), p3(x + 6, y - 6, z), t, 4),
  ]
}

fn mark4(x: Int, y: Int, w: Int, t: Int) -> List(Path) {
  [
    seg(p4(x - 6, y - 6, 0, w), p4(x + 6, y + 6, 0, w), t, 4),
    seg(p4(x - 6, y + 6, 0, w), p4(x + 6, y - 6, 0, w), t, 4),
  ]
}

fn iabs(n: Int) -> Int {
  case n < 0 {
    True -> 0 - n
    False -> n
  }
}

/// Tent spike on baseline `base`, peaking at `peak` — counterexample curve.
fn spike_y(x: Int, peak: Int, half: Int, height: Int, base: Int) -> Int {
  let d = iabs(x - peak)
  case d < half {
    True -> base + height * { half - d } / half
    False -> base
  }
}

fn graph_spike(xmin: Int, xmax: Int, step: Int, peak: Int, half: Int, height: Int, base: Int, t0: Int, thick: Int) -> List(Path) {
  case xmin >= xmax {
    True -> []
    False -> {
      let x1 = xmin + step
      let a = Point(xmin, spike_y(xmin, peak, half, height, base))
      let b = Point(x1, spike_y(x1, peak, half, height, base))
      [seg(a, b, t0 + xmin / 30, thick), ..graph_spike(x1, xmax, step, peak, half, height, base, t0, thick)]
    }
  }
}

fn graph_spike3(xmin: Int, xmax: Int, step: Int, peak: Int, half: Int, height: Int, base: Int, z: Int, t0: Int, thick: Int) -> List(Path) {
  case xmin >= xmax {
    True -> []
    False -> {
      let x1 = xmin + step
      let a = p3(xmin, spike_y(xmin, peak, half, height, base), z)
      let b = p3(x1, spike_y(x1, peak, half, height, base), z)
      [seg(a, b, t0 + xmin / 30, thick), ..graph_spike3(x1, xmax, step, peak, half, height, base, z, t0, thick)]
    }
  }
}

fn graph_spike4(xmin: Int, xmax: Int, step: Int, peak: Int, half: Int, height: Int, base: Int, w: Int, t0: Int, thick: Int) -> List(Path) {
  case xmin >= xmax {
    True -> []
    False -> {
      let x1 = xmin + step
      let a = p4(xmin, spike_y(xmin, peak, half, height, base), 0, w)
      let b = p4(x1, spike_y(x1, peak, half, height, base), 0, w)
      [seg(a, b, t0 + xmin / 30, thick), ..graph_spike4(x1, xmax, step, peak, half, height, base, w, t0, thick)]
    }
  }
}

fn violates(y: Int, y0: Int, eps: Int) -> Bool {
  case iabs(y - y0) >= eps {
    True -> True
    False -> False
  }
}

/// Inside the δ-window: red (8) where the spike leaves f(x₀)±ε.
fn spike_fail_win(xmin: Int, xmax: Int, step: Int, peak: Int, half: Int, height: Int, base: Int, t0: Int, x0: Int, delta: Int, y0: Int, eps: Int) -> List(Path) {
  case xmin >= xmax {
    True -> []
    False -> {
      let x1 = xmin + step
      let rest = spike_fail_win(x1, xmax, step, peak, half, height, base, t0, x0, delta, y0, eps)
      let y_l = spike_y(xmin, peak, half, height, base)
      let y_r = spike_y(x1, peak, half, height, base)
      list.append(clip_fail2(xmin, y_l, x1, y_r, x0, delta, y0, eps, t0 + xmin / 30), rest)
    }
  }
}

fn spike_fail_win3(xmin: Int, xmax: Int, step: Int, peak: Int, half: Int, height: Int, base: Int, z: Int, t0: Int, x0: Int, delta: Int, y0: Int, eps: Int) -> List(Path) {
  case xmin >= xmax {
    True -> []
    False -> {
      let x1 = xmin + step
      let rest = spike_fail_win3(x1, xmax, step, peak, half, height, base, z, t0, x0, delta, y0, eps)
      let y_l = spike_y(xmin, peak, half, height, base)
      let y_r = spike_y(x1, peak, half, height, base)
      list.append(clip_fail3(xmin, y_l, x1, y_r, z, x0, delta, y0, eps, t0 + xmin / 30), rest)
    }
  }
}

fn spike_fail_win4(xmin: Int, xmax: Int, step: Int, peak: Int, half: Int, height: Int, base: Int, w: Int, t0: Int, x0: Int, delta: Int, y0: Int, eps: Int) -> List(Path) {
  case xmin >= xmax {
    True -> []
    False -> {
      let x1 = xmin + step
      let rest = spike_fail_win4(x1, xmax, step, peak, half, height, base, w, t0, x0, delta, y0, eps)
      let y_l = spike_y(xmin, peak, half, height, base)
      let y_r = spike_y(x1, peak, half, height, base)
      list.append(clip_fail4(xmin, y_l, x1, y_r, w, x0, delta, y0, eps, t0 + xmin / 30), rest)
    }
  }
}

fn clip_fail2(x_l: Int, y_l: Int, x_r: Int, y_r: Int, x0: Int, delta: Int, y0: Int, eps: Int, t: Int) -> List(Path) {
  let lo = x0 - delta
  let hi = x0 + delta
  let a = imax(x_l, lo)
  let b = imin(x_r, hi)
  case a < b {
    True -> {
      let ya = lerp_y(x_l, y_l, x_r, y_r, a)
      let yb = lerp_y(x_l, y_l, x_r, y_r, b)
      let thick = case violates(ya, y0, eps) {
        True -> 8
        False -> case violates(yb, y0, eps) {
          True -> 8
          False -> 5
        }
      }
      case thick {
        8 -> [seg(Point(a, ya), Point(b, yb), t, 8)]
        _ -> []
      }
    }
    False -> []
  }
}

fn clip_fail3(x_l: Int, y_l: Int, x_r: Int, y_r: Int, z: Int, x0: Int, delta: Int, y0: Int, eps: Int, t: Int) -> List(Path) {
  let lo = x0 - delta
  let hi = x0 + delta
  let a = imax(x_l, lo)
  let b = imin(x_r, hi)
  case a < b {
    True -> {
      let ya = lerp_y(x_l, y_l, x_r, y_r, a)
      let yb = lerp_y(x_l, y_l, x_r, y_r, b)
      case case violates(ya, y0, eps) {
        True -> True
        False -> violates(yb, y0, eps)
      } {
        True -> [seg(p3(a, ya, z), p3(b, yb, z), t, 8)]
        False -> []
      }
    }
    False -> []
  }
}

fn clip_fail4(x_l: Int, y_l: Int, x_r: Int, y_r: Int, w: Int, x0: Int, delta: Int, y0: Int, eps: Int, t: Int) -> List(Path) {
  let lo = x0 - delta
  let hi = x0 + delta
  let a = imax(x_l, lo)
  let b = imin(x_r, hi)
  case a < b {
    True -> {
      let ya = lerp_y(x_l, y_l, x_r, y_r, a)
      let yb = lerp_y(x_l, y_l, x_r, y_r, b)
      case case violates(ya, y0, eps) {
        True -> True
        False -> violates(yb, y0, eps)
      } {
        True -> [seg(p4(a, ya, 0, w), p4(b, yb, 0, w), t, 8)]
        False -> []
      }
    }
    False -> []
  }
}
"

// ── Pointwise vs uniform ──────────────────────────────────────────────────────

const pw_unif_2d = "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let uniform = shape_slider >= 50
  let n = 3
  let spike = 40 + case_param
  let eps = 35
  list.flatten([
    square_frame(420, 0),
    axis(2),
    glyph_f(Point(-450, -450), 14, 4),
    graph_wave(-320, 320, 40, 40, 0, 6, 5),
    case uniform {
      True -> list.append(tube2(-320, 320, 40, 0, eps, 20), glyph_e(Point(380, 40 + eps + 20), 12, 40))
      False -> []
    },
    family2(0, n, spike, uniform),
  ])
}

fn family2(i: Int, n: Int, spike: Int, uniform: Bool) -> List(Path) {
  case i >= n {
    True -> []
    False -> {
      let phase = 4 + i * 3
      // Pointwise: tall spikes allowed. Uniform: stay inside the ε-tube.
      let amp = case uniform {
        True -> 40 + spike / { i + 8 }
        False -> 40 + spike / { i + 2 }
      }
      list.append(graph_wave(-320, 320, 40, amp, phase, 50 + i * 4, 2), family2(i + 1, n, spike, uniform))
    }
  }
}
" <> geom

const pw_unif_3d = "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let uniform = shape_slider >= 50
  let n = 3
  let spike = 30 + case_param / 2
  let eps = 28
  list.flatten([
    cube_frame(260, 0),
    glyph_f(Point(-400, -340), 14, 4),
    graph_wave3(-220, 220, 40, 40, 0, 0, 6, 5),
    case uniform {
      True -> list.append(
        graph_wave3(-220, 220, 40, 40 + eps, 0, 0, 20, 2),
        graph_wave3(-220, 220, 40, 40 - eps, 0, 0, 22, 2),
      )
      False -> []
    },
    family3(0, n, spike, uniform),
  ])
}

fn family3(i: Int, n: Int, spike: Int, uniform: Bool) -> List(Path) {
  case i >= n {
    True -> []
    False -> {
      let z = 0 - 80 + i * 50
      let amp = case uniform {
        True -> 40 + spike / { i + 8 }
        False -> 40 + spike / { i + 2 }
      }
      list.append(graph_wave3(-220, 220, 40, amp, 4 + i * 2, z, 30 + i * 4, 2), family3(i + 1, n, spike, uniform))
    }
  }
}
" <> geom

const pw_unif_4d = "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let uniform = shape_slider >= 50
  let n = 3
  let spike = 24 + case_param / 3
  let eps = 24
  list.flatten([
    tesseract_frame(180, 0),
    glyph_f(Point(-420, -360), 14, 4),
    graph_wave4(-180, 180, 40, 36, 0, 0, 6, 5),
    case uniform {
      True -> list.append(
        graph_wave4(-180, 180, 40, 36 + eps, 0, 0, 20, 2),
        graph_wave4(-180, 180, 40, 36 - eps, 0, 0, 22, 2),
      )
      False -> []
    },
    family4(0, n, spike, uniform),
  ])
}

fn family4(i: Int, n: Int, spike: Int, uniform: Bool) -> List(Path) {
  case i >= n {
    True -> []
    False -> {
      let w = 0 - 120 + i * 80
      let amp = case uniform {
        True -> 36 + spike / { i + 8 }
        False -> 36 + spike / { i + 2 }
      }
      list.append(graph_wave4(-180, 180, 40, amp, 3 + i * 2, w, 30 + i * 4, 2), family4(i + 1, n, spike, uniform))
    }
  }
}
" <> geom

// ── Equicontinuity ────────────────────────────────────────────────────────────
// Equicontinuous: one δ for every f (green in the window). Fails: family stays
// muted in the background; a separated spike counterexample breaks f(x₀)±ε
// inside δ — that arc is thick red.

const equi_2d = "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let equi = shape_slider < 50
  let eps = 40
  let delta = eps
  let x0 = snap_down(case_param - 50, 40)
  let n = 5
  // Counterexample sits on its own baseline so it does not stack on the family.
  let base = 0 - 170
  let peak = x0 + delta / 2
  let half = delta / 2
  let height = eps + 140
  list.flatten([
    square_frame(420, 0),
    axis(2),
    glyph_f(Point(-450, -450), 14, 4),
    case equi {
      True -> list.flatten([
        family_full(0, n, 6),
        point_marker(x0, 20),
        delta_interval(x0, delta, 30),
        local_strips(0, n, x0, delta, eps, 6),
        glyph_e(Point(x0 + delta + 28, wave_y(x0, 35, 2) + eps + 18), 12, 120),
      ])
      False -> list.flatten([
        // Muted background family (no green clutter).
        family_full(0, 3, 6),
        point_marker(x0, 20),
        delta_interval(x0, delta, 30),
        // Whole spike on a separate baseline; red = leaves the ε-strip in δ.
        graph_spike(-320, 320, 8, peak, half, height, base, 50, 2),
        spike_fail_win(-320, 320, 8, peak, half, height, base, 70, x0, delta, base, eps),
        [
          seg(Point(x0 - delta, base - eps), Point(x0 + delta, base - eps), 90, 2),
          seg(Point(x0 - delta, base + eps), Point(x0 + delta, base + eps), 91, 2),
          seg(Point(x0 - delta, base - eps), Point(x0 - delta, base + eps), 92, 2),
          seg(Point(x0 + delta, base - eps), Point(x0 + delta, base + eps), 93, 2),
          seg(Point(-320, base), Point(320, base), 94, 1),
        ],
        mark(Point(x0, base), 100),
        glyph_e(Point(x0 + delta + 28, base + eps + 18), 12, 110),
      ])
    },
  ])
}

fn family_full(i: Int, n: Int, t0: Int) -> List(Path) {
  case i >= n {
    True -> []
    False -> list.append(
      graph_wave(-320, 320, 40, 28 + i * 7, 1 + i * 4, t0 + i * 3, 2),
      family_full(i + 1, n, t0),
    )
  }
}

fn point_marker(x0: Int, t: Int) -> List(Path) {
  [
    seg(Point(x0, -12), Point(x0, 12), t, 4),
    seg(Point(x0 - 10, 0), Point(x0 + 10, 0), t, 4),
  ]
}

fn delta_interval(x0: Int, delta: Int, t: Int) -> List(Path) {
  [
    seg(Point(x0 - delta, -8), Point(x0 - delta, 8), t, 6),
    seg(Point(x0 + delta, -8), Point(x0 + delta, 8), t, 6),
    seg(Point(x0 - delta, 0), Point(x0 + delta, 0), t, 6),
  ]
}

fn local_strips(i: Int, n: Int, x0: Int, delta: Int, eps: Int, t0: Int) -> List(Path) {
  case i >= n {
    True -> []
    False -> {
      let amp = 28 + i * 7
      let phase = 1 + i * 4
      let y0 = wave_y(x0, amp, phase)
      list.append(
        list.flatten([
          [
            seg(Point(x0 - delta, y0 - eps), Point(x0 + delta, y0 - eps), 40 + i * 3, 2),
            seg(Point(x0 - delta, y0 + eps), Point(x0 + delta, y0 + eps), 40 + i * 3 + 1, 2),
          ],
          graph_wave_win(-320, 320, 40, amp, phase, t0 + i * 3, 5, x0, delta),
          mark(Point(x0, y0), 55 + i * 2),
        ]),
        local_strips(i + 1, n, x0, delta, eps, t0),
      )
    }
  }
}
" <> geom

const equi_3d = "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let equi = shape_slider < 50
  let eps = 36
  let delta = eps
  let x0 = snap_down(case_param - 50, 40)
  let n = 5
  let base = 0 - 120
  let peak = x0 + delta / 2
  let half = delta / 2
  let height = eps + 110
  let z_bad = 140
  list.flatten([
    cube_frame(260, 0),
    glyph_f(Point(-400, -340), 14, 4),
    case equi {
      True -> list.flatten([
        family_full3(0, n, 6),
        local_strips3(0, n, x0, delta, eps, 6),
        glyph_e(p3(x0 + delta + 24, 40, 0), 12, 120),
      ])
      False -> list.flatten([
        family_full3(0, 3, 6),
        [
          seg(p3(x0 - delta, -8, 0), p3(x0 - delta, 8, 0), 20, 6),
          seg(p3(x0 + delta, -8, 0), p3(x0 + delta, 8, 0), 21, 6),
          seg(p3(x0 - delta, 0, 0), p3(x0 + delta, 0, 0), 22, 6),
        ],
        graph_spike3(-200, 200, 8, peak, half, height, base, z_bad, 50, 2),
        spike_fail_win3(-200, 200, 8, peak, half, height, base, z_bad, 70, x0, delta, base, eps),
        [
          seg(p3(x0 - delta, -8, z_bad), p3(x0 - delta, 8, z_bad), 90, 6),
          seg(p3(x0 + delta, -8, z_bad), p3(x0 + delta, 8, z_bad), 91, 6),
          seg(p3(x0 - delta, 0, z_bad), p3(x0 + delta, 0, z_bad), 92, 6),
          seg(p3(x0 - delta, base - eps, z_bad), p3(x0 + delta, base - eps, z_bad), 94, 2),
          seg(p3(x0 - delta, base + eps, z_bad), p3(x0 + delta, base + eps, z_bad), 95, 2),
          seg(p3(x0 - delta, base - eps, z_bad), p3(x0 - delta, base + eps, z_bad), 96, 2),
          seg(p3(x0 + delta, base - eps, z_bad), p3(x0 + delta, base + eps, z_bad), 97, 2),
        ],
        mark3(x0, base, z_bad, 100),
        glyph_e(p3(x0 + delta + 24, base + eps + 16, z_bad), 12, 110),
      ])
    },
  ])
}

fn family_full3(i: Int, n: Int, t0: Int) -> List(Path) {
  case i >= n {
    True -> []
    False -> {
      let z = 0 - 70 + i * 28
      list.append(graph_wave3(-200, 200, 40, 24 + i * 5, 1 + i * 3, z, t0 + i * 3, 2), family_full3(i + 1, n, t0))
    }
  }
}

fn local_strips3(i: Int, n: Int, x0: Int, delta: Int, eps: Int, t0: Int) -> List(Path) {
  case i >= n {
    True -> []
    False -> {
      let amp = 24 + i * 5
      let phase = 1 + i * 3
      let z = 0 - 70 + i * 28
      let y0 = wave_y(x0, amp, phase)
      list.append(
        list.flatten([
          [
            seg(p3(x0 - delta, -8, z), p3(x0 - delta, 8, z), 30 + i * 2, 6),
            seg(p3(x0 + delta, -8, z), p3(x0 + delta, 8, z), 31 + i * 2, 6),
            seg(p3(x0 - delta, 0, z), p3(x0 + delta, 0, z), 32 + i * 2, 6),
            seg(p3(x0 - delta, y0 - eps, z), p3(x0 + delta, y0 - eps, z), 40 + i * 3, 2),
            seg(p3(x0 - delta, y0 + eps, z), p3(x0 + delta, y0 + eps, z), 40 + i * 3 + 1, 2),
          ],
          graph_wave3_win(-200, 200, 40, amp, phase, z, t0 + i * 3, 5, x0, delta),
          mark3(x0, y0, z, 55 + i * 2),
        ]),
        local_strips3(i + 1, n, x0, delta, eps, t0),
      )
    }
  }
}
" <> geom

const equi_4d = "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let equi = shape_slider < 50
  let eps = 32
  let delta = eps
  let x0 = snap_down(case_param - 50, 40)
  let n = 5
  let base = 0 - 100
  let peak = x0 + delta / 2
  let half = delta / 2
  let height = eps + 95
  let w_bad = 150
  list.flatten([
    tesseract_frame(170, 0),
    glyph_f(Point(-420, -360), 14, 4),
    case equi {
      True -> list.flatten([
        family_full4(0, n, 6),
        local_strips4(0, n, x0, delta, eps, 6),
        glyph_e(p4(x0 + delta + 22, 36, 0, 0), 12, 120),
      ])
      False -> list.flatten([
        family_full4(0, 3, 6),
        [
          seg(p4(x0 - delta, -8, 0, 0), p4(x0 - delta, 8, 0, 0), 20, 6),
          seg(p4(x0 + delta, -8, 0, 0), p4(x0 + delta, 8, 0, 0), 21, 6),
          seg(p4(x0 - delta, 0, 0, 0), p4(x0 + delta, 0, 0, 0), 22, 6),
        ],
        graph_spike4(-160, 160, 8, peak, half, height, base, w_bad, 50, 2),
        spike_fail_win4(-160, 160, 8, peak, half, height, base, w_bad, 70, x0, delta, base, eps),
        [
          seg(p4(x0 - delta, -8, 0, w_bad), p4(x0 - delta, 8, 0, w_bad), 90, 6),
          seg(p4(x0 + delta, -8, 0, w_bad), p4(x0 + delta, 8, 0, w_bad), 91, 6),
          seg(p4(x0 - delta, 0, 0, w_bad), p4(x0 + delta, 0, 0, w_bad), 92, 6),
          seg(p4(x0 - delta, base - eps, 0, w_bad), p4(x0 + delta, base - eps, 0, w_bad), 94, 2),
          seg(p4(x0 - delta, base + eps, 0, w_bad), p4(x0 + delta, base + eps, 0, w_bad), 95, 2),
          seg(p4(x0 - delta, base - eps, 0, w_bad), p4(x0 - delta, base + eps, 0, w_bad), 96, 2),
          seg(p4(x0 + delta, base - eps, 0, w_bad), p4(x0 + delta, base + eps, 0, w_bad), 97, 2),
        ],
        mark4(x0, base, w_bad, 100),
        glyph_e(p4(x0 + delta + 22, base + eps + 14, 0, w_bad), 12, 110),
      ])
    },
  ])
}

fn family_full4(i: Int, n: Int, t0: Int) -> List(Path) {
  case i >= n {
    True -> []
    False -> {
      let w = 0 - 80 + i * 32
      list.append(graph_wave4(-160, 160, 40, 20 + i * 4, 1 + i * 3, w, t0 + i * 3, 2), family_full4(i + 1, n, t0))
    }
  }
}

fn local_strips4(i: Int, n: Int, x0: Int, delta: Int, eps: Int, t0: Int) -> List(Path) {
  case i >= n {
    True -> []
    False -> {
      let amp = 20 + i * 4
      let phase = 1 + i * 3
      let w = 0 - 80 + i * 32
      let y0 = wave_y(x0, amp, phase)
      list.append(
        list.flatten([
          [
            seg(p4(x0 - delta, -8, 0, w), p4(x0 - delta, 8, 0, w), 30 + i * 2, 6),
            seg(p4(x0 + delta, -8, 0, w), p4(x0 + delta, 8, 0, w), 31 + i * 2, 6),
            seg(p4(x0 - delta, 0, 0, w), p4(x0 + delta, 0, 0, w), 32 + i * 2, 6),
            seg(p4(x0 - delta, y0 - eps, 0, w), p4(x0 + delta, y0 - eps, 0, w), 40 + i * 3, 2),
            seg(p4(x0 - delta, y0 + eps, 0, w), p4(x0 + delta, y0 + eps, 0, w), 40 + i * 3 + 1, 2),
          ],
          graph_wave4_win(-160, 160, 40, amp, phase, w, t0 + i * 3, 5, x0, delta),
          mark4(x0, y0, w, 55 + i * 2),
        ]),
        local_strips4(i + 1, n, x0, delta, eps, t0),
      )
    }
  }
}
" <> geom

// ── Uniform continuity ────────────────────────────────────────────────────────

const ucont_2d = "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let eps = 25 + shape_slider / 2
  let a = case_param - 50
  let delta = 16 + eps / 3
  list.flatten([
    square_frame(420, 0),
    axis(2),
    graph_wave(-320, 320, 40, 55, 1, 6, 5),
    // Same δ at several x — the uniform-continuity point.
    local_box(a - 160, eps, delta, 40),
    local_box(a, eps, delta, 50),
    local_box(a + 160, eps, delta, 60),
    glyph_f(Point(-450, -450), 14, 4),
    glyph_e(Point(360, wave_y(a, 55, 1) + eps + 20), 12, 80),
  ])
}

fn local_box(x: Int, eps: Int, delta: Int, t: Int) -> List(Path) {
  let y = wave_y(x, 55, 1)
  list.flatten([
    delta_window(x, delta, t),
    [
      seg(Point(x - delta, y - eps), Point(x + delta, y - eps), t + 2, 2),
      seg(Point(x - delta, y + eps), Point(x + delta, y + eps), t + 3, 2),
      seg(Point(x - delta, y - eps), Point(x - delta, y + eps), t + 3, 2),
      seg(Point(x + delta, y - eps), Point(x + delta, y + eps), t + 3, 2),
    ],
  ])
}
" <> geom

const ucont_3d = "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let eps = 20 + shape_slider / 3
  let a = case_param - 50
  let delta = 14 + eps / 3
  list.flatten([
    cube_frame(260, 0),
    glyph_f(Point(-400, -340), 14, 4),
    graph_wave3(-200, 200, 40, 45, 1, 0, 6, 5),
    uwin3(a - 100, delta, 40),
    uwin3(a, delta, 48),
    uwin3(a + 100, delta, 56),
  ])
}

fn uwin3(x: Int, delta: Int, t: Int) -> List(Path) {
  [
    seg(p3(x - delta, -14, 0), p3(x - delta, 14, 0), t, 6),
    seg(p3(x + delta, -14, 0), p3(x + delta, 14, 0), t + 1, 6),
    seg(p3(x - delta, 0, 0), p3(x + delta, 0, 0), t + 2, 6),
  ]
}
" <> geom

const ucont_4d = "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let eps = 16 + shape_slider / 4
  let a = case_param - 50
  let delta = 12 + eps / 3
  list.flatten([
    tesseract_frame(170, 0),
    glyph_f(Point(-420, -360), 14, 4),
    graph_wave4(-160, 160, 40, 36, 1, 0, 6, 5),
    uwin4(a - 80, delta, 40),
    uwin4(a, delta, 48),
    uwin4(a + 80, delta, 56),
  ])
}

fn uwin4(x: Int, delta: Int, t: Int) -> List(Path) {
  [
    seg(p4(x - delta, -12, 0, 0), p4(x - delta, 12, 0, 0), t, 6),
    seg(p4(x + delta, -12, 0, 0), p4(x + delta, 12, 0, 0), t + 1, 6),
    seg(p4(x - delta, 0, 0, 0), p4(x + delta, 0, 0, 0), t + 2, 6),
  ]
}
" <> geom

// ── Arzelà–Ascoli ─────────────────────────────────────────────────────────────

const aa_2d = "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let tight = 10 + shape_slider / 4
  let bound = 50 + case_param / 2
  let n = 3
  list.flatten([
    square_frame(420, 0),
    axis(2),
    [
      seg(Point(-320, bound), Point(320, bound), 4, 6),
      seg(Point(-320, 0 - bound), Point(320, 0 - bound), 6, 6),
    ],
    // M = pointwise bound; K marks the packed relatively compact family.
    glyph_m(Point(-450, bound + 28), 14, 8),
    glyph_k(Point(360, 0 - bound - 36), 14, 10),
    aa_family(0, n, tight, 20),
    glyph_f(Point(-450, -450), 14, 4),
  ])
}

fn aa_family(i: Int, n: Int, tight: Int, t0: Int) -> List(Path) {
  case i >= n {
    True -> []
    False -> list.append(graph_wave(-320, 320, 40, 40 + tight / 2, i * 4 + tight / 10, t0 + i * 4, 2), aa_family(i + 1, n, tight, t0))
  }
}
" <> geom

const aa_3d = "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let tight = 8 + shape_slider / 5
  let bound = 40 + case_param / 3
  list.flatten([
    cube_frame(260, 0),
    glyph_k(Point(-400, -340), 14, 8),
    [
      seg(p3(-200, bound, 0), p3(200, bound, 0), 4, 6),
      seg(p3(-200, 0 - bound, 0), p3(200, 0 - bound, 0), 6, 6),
    ],
    aa_family3(0, 3, tight, 20),
  ])
}

fn aa_family3(i: Int, n: Int, tight: Int, t0: Int) -> List(Path) {
  case i >= n {
    True -> []
    False -> {
      let z = 0 - 60 + i * 40
      list.append(graph_wave3(-180, 180, 40, 32 + tight / 2, i * 3, z, t0 + i * 4, 2), aa_family3(i + 1, n, tight, t0))
    }
  }
}
" <> geom

const aa_4d = "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let tight = 6 + shape_slider / 6
  list.flatten([
    tesseract_frame(170, 0),
    glyph_k(Point(-420, -360), 14, 8),
    aa_family4(0, 3, tight, 20),
  ])
}

fn aa_family4(i: Int, n: Int, tight: Int, t0: Int) -> List(Path) {
  case i >= n {
    True -> []
    False -> {
      let w = 0 - 90 + i * 60
      list.append(graph_wave4(-140, 140, 40, 28 + tight / 2, i * 3, w, t0 + i * 4, 2), aa_family4(i + 1, n, tight, t0))
    }
  }
}
" <> geom
