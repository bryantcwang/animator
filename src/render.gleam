//// Convert each shape into a list of points called a RenderPath.

import lustre/effect.{type Effect}
import shape.{type Path, type Point, Line}

/// One path as canvas.mjs setDrawing consumes it (field by field): the
/// polyline, stroke colour/width, and the start and end times (in tenths of a second)
/// between which the reveal runs — so the renderer's clock needs no shape
/// knowledge.
pub type RenderPath {
  RenderPath(
    points: List(Point),
    thickness: Float,
    color: String,
    start: Float,
    end: Float,
  )
}

// ── The canvas (canvas.mjs) ───────────────────────────────────────────────────

/// Replace the drawing being animated in the page's
/// `<canvas id="animation-canvas">` element. If that element doesn't appear within
/// about 10 seconds, this logs an error to the browser console. This keeps the
/// current time, so a drawing that replaces a finished one appears complete. To
/// animate it from the start, also call reset_clock.
@external(javascript, "./canvas.mjs", "setDrawing")
pub fn set_drawing(paths: List(RenderPath)) -> Nil

/// Set the animation's speed, as a multiple of its normal speed: 1.0 is normal and
/// is where it starts, 0.0 pauses, and a negative rate plays it backward.
/// Time stops at the start of the drawing and when its last path finishes, so
/// playing a finished drawing again takes a call to reset_clock.
@external(javascript, "./canvas.mjs", "setSpeed")
pub fn set_speed(rate: Float) -> Nil

/// Jump the animation back to its start, where the canvas is empty.
@external(javascript, "./canvas.mjs", "resetClock")
pub fn reset_clock() -> Nil

/// Enable/disable trackpad wheel zoom (on for every drawing by default).
@external(javascript, "./canvas.mjs", "setZoomEnabled")
pub fn set_zoom_enabled(enabled: Bool) -> Nil

/// Enable left-drag orbit — only for 3D/4D projected drawings.
@external(javascript, "./canvas.mjs", "setOrbitEnabled")
pub fn set_orbit_enabled(enabled: Bool) -> Nil

/// "none" | "orbit" | "pan" | "near-pan" — pan moves 2D balls; near-pan pans
/// only when grabbing near the ball (else orbit) in 3D/4D.
@external(javascript, "./canvas.mjs", "setDragMode")
pub fn set_drag_mode(mode: String) -> Nil

/// Hit target for near-pan / grab (ambient coords). r <= 0 clears.
@external(javascript, "./canvas.mjs", "setPanHit")
pub fn set_pan_hit(
  x: Int,
  y: Int,
  z: Int,
  w: Int,
  r: Int,
  dim: Int,
  yaw: Int,
  pitch: Int,
) -> Nil

/// Discrete lattice for click-to-pick center. n <= 0 clears.
@external(javascript, "./canvas.mjs", "setLatticePick")
pub fn set_lattice_pick(n: Int, step: Int, dim: Int, yaw: Int, pitch: Int) -> Nil

@external(javascript, "./canvas.mjs", "mountViewControls")
fn do_mount_view_controls(
  on_orbit: fn(Float, Float) -> Nil,
  on_pan: fn(Float, Float, Float, Float) -> Nil,
  on_pick: fn(Float, Float, Float, Float) -> Nil,
) -> Nil

/// Multiply the canvas view zoom (trackpad/buttons); returns the new zoom.
@external(javascript, "./canvas.mjs", "zoomBy")
pub fn zoom_by(factor: Float) -> Float

@external(javascript, "./canvas.mjs", "resetViewZoom")
pub fn reset_view_zoom() -> Float

/// Route canvas orbit/pan/pick into the app. Safe to call once at init.
/// Pan deltas are ambient (dx, dy, dz, dw); dz/dw are 0 in 2D.
/// Pick sets an absolute ambient center (discrete lattice click).
pub fn mount_view_controls(
  on_orbit: fn(Float, Float) -> msg,
  on_pan: fn(Float, Float, Float, Float) -> msg,
  on_pick: fn(Float, Float, Float, Float) -> msg,
) -> Effect(msg) {
  effect.from(fn(dispatch) {
    do_mount_view_controls(
      fn(dx, dy) { dispatch(on_orbit(dx, dy)) },
      fn(dx, dy, dz, dw) { dispatch(on_pan(dx, dy, dz, dw)) },
      fn(x, y, z, w) { dispatch(on_pick(x, y, z, w)) },
    )
  })
}

pub fn render_path(path: Path, color: String) -> RenderPath {
  case path.shape {
    Line(a, b) ->
      RenderPath([a, b], path.thickness, color, path.start, path.end)
  }
}
