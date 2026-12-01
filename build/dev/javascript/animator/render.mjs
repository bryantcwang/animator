//# sourceMappingURL=render.mjs.map
import * as $effect from "../lustre/lustre/effect.mjs";
import {
  setDrawing as set_drawing,
  setSpeed as set_speed,
  resetClock as reset_clock,
  setZoomEnabled as set_zoom_enabled,
  setOrbitEnabled as set_orbit_enabled,
  setDragMode as set_drag_mode,
  setPanHit as set_pan_hit,
  setLatticePick as set_lattice_pick,
  mountViewControls as do_mount_view_controls,
  zoomBy as zoom_by,
  resetViewZoom as reset_view_zoom,
} from "./canvas.mjs";
import {
  List$Empty$const as $List$Empty$const,
  prepend as listPrepend,
  CustomType as $CustomType,
} from "./gleam.mjs";
import * as $shape from "./shape.mjs";
import { Line } from "./shape.mjs";

export {
  reset_clock,
  reset_view_zoom,
  set_drag_mode,
  set_drawing,
  set_lattice_pick,
  set_orbit_enabled,
  set_pan_hit,
  set_speed,
  set_zoom_enabled,
  zoom_by,
};

export class RenderPath extends $CustomType {
  constructor(points, thickness, color, start, end) {
    super();
    this.points = points;
    this.thickness = thickness;
    this.color = color;
    this.start = start;
    this.end = end;
  }
}
export const RenderPath$RenderPath = (points, thickness, color, start, end) =>
  new RenderPath(points, thickness, color, start, end);
export const RenderPath$isRenderPath = (value) => value instanceof RenderPath;
export const RenderPath$RenderPath$points = (value) => value.points;
export const RenderPath$RenderPath$0 = (value) => value.points;
export const RenderPath$RenderPath$thickness = (value) => value.thickness;
export const RenderPath$RenderPath$1 = (value) => value.thickness;
export const RenderPath$RenderPath$color = (value) => value.color;
export const RenderPath$RenderPath$2 = (value) => value.color;
export const RenderPath$RenderPath$start = (value) => value.start;
export const RenderPath$RenderPath$3 = (value) => value.start;
export const RenderPath$RenderPath$end = (value) => value.end;
export const RenderPath$RenderPath$4 = (value) => value.end;

/**
 * Route canvas orbit/pan/pick into the app. Safe to call once at init.
 * Pan deltas are ambient (dx, dy, dz, dw); dz/dw are 0 in 2D.
 * Pick sets an absolute ambient center (discrete lattice click).
 */
export function mount_view_controls(on_orbit, on_pan, on_pick) {
  return $effect.from(
    (dispatch) => {
      return do_mount_view_controls(
        (dx, dy) => { return dispatch(on_orbit(dx, dy)); },
        (dx, dy, dz, dw) => { return dispatch(on_pan(dx, dy, dz, dw)); },
        (x, y, z, w) => { return dispatch(on_pick(x, y, z, w)); },
      );
    },
  );
}

export function render_path(path, color) {
  let $ = path.shape;
  let a = $.start;
  let b = $.end;
  return new RenderPath(
    listPrepend(a, listPrepend(b, $List$Empty$const)),
    path.thickness,
    color,
    path.start,
    path.end,
  );
}
