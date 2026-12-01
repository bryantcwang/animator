//# sourceMappingURL=function_spaces.mjs.map
import * as $list from "../gleam_stdlib/gleam/list.mjs";
import * as $option from "../gleam_stdlib/gleam/option.mjs";
import { Some, Option$None$const } from "../gleam_stdlib/gleam/option.mjs";
import {
  Ok,
  Empty as $Empty,
  List$Empty$const as $List$Empty$const,
  prepend as listPrepend,
  CustomType as $CustomType,
} from "./gleam.mjs";
import * as $topology from "./topology.mjs";
import { Dim2, Dim3, Dim4, Dimension$Dim2$const } from "./topology.mjs";

export class LegendEntry extends $CustomType {
  constructor(symbol, meaning) {
    super();
    this.symbol = symbol;
    this.meaning = meaning;
  }
}
export const LegendEntry$LegendEntry = (symbol, meaning) =>
  new LegendEntry(symbol, meaning);
export const LegendEntry$isLegendEntry = (value) =>
  value instanceof LegendEntry;
export const LegendEntry$LegendEntry$symbol = (value) => value.symbol;
export const LegendEntry$LegendEntry$0 = (value) => value.symbol;
export const LegendEntry$LegendEntry$meaning = (value) => value.meaning;
export const LegendEntry$LegendEntry$1 = (value) => value.meaning;

export class Concept extends $CustomType {
  constructor(name, title, slider_label, case_label, blurb, legend, source_2d, source_3d, source_4d) {
    super();
    this.name = name;
    this.title = title;
    this.slider_label = slider_label;
    this.case_label = case_label;
    this.blurb = blurb;
    this.legend = legend;
    this.source_2d = source_2d;
    this.source_3d = source_3d;
    this.source_4d = source_4d;
  }
}
export const Concept$Concept = (name, title, slider_label, case_label, blurb, legend, source_2d, source_3d, source_4d) =>
  new Concept(name,
  title,
  slider_label,
  case_label,
  blurb,
  legend,
  source_2d,
  source_3d,
  source_4d);
export const Concept$isConcept = (value) => value instanceof Concept;
export const Concept$Concept$name = (value) => value.name;
export const Concept$Concept$0 = (value) => value.name;
export const Concept$Concept$title = (value) => value.title;
export const Concept$Concept$1 = (value) => value.title;
export const Concept$Concept$slider_label = (value) => value.slider_label;
export const Concept$Concept$2 = (value) => value.slider_label;
export const Concept$Concept$case_label = (value) => value.case_label;
export const Concept$Concept$3 = (value) => value.case_label;
export const Concept$Concept$blurb = (value) => value.blurb;
export const Concept$Concept$4 = (value) => value.blurb;
export const Concept$Concept$legend = (value) => value.legend;
export const Concept$Concept$5 = (value) => value.legend;
export const Concept$Concept$source_2d = (value) => value.source_2d;
export const Concept$Concept$6 = (value) => value.source_2d;
export const Concept$Concept$source_3d = (value) => value.source_3d;
export const Concept$Concept$7 = (value) => value.source_3d;
export const Concept$Concept$source_4d = (value) => value.source_4d;
export const Concept$Concept$8 = (value) => value.source_4d;

const geom = "\nfn view_yaw() -> Int { 0 }\n\nfn view_pitch() -> Int { 0 }\n\nfn unit_cos(k: Int) -> Int {\n  let i = k % 32\n  case i {\n    0 -> 1000\n    1 -> 981\n    2 -> 924\n    3 -> 831\n    4 -> 707\n    5 -> 556\n    6 -> 383\n    7 -> 195\n    8 -> 0\n    9 -> 0 - 195\n    10 -> 0 - 383\n    11 -> 0 - 556\n    12 -> 0 - 707\n    13 -> 0 - 831\n    14 -> 0 - 924\n    15 -> 0 - 981\n    16 -> 0 - 1000\n    17 -> 0 - 981\n    18 -> 0 - 924\n    19 -> 0 - 831\n    20 -> 0 - 707\n    21 -> 0 - 556\n    22 -> 0 - 383\n    23 -> 0 - 195\n    24 -> 0\n    25 -> 195\n    26 -> 383\n    27 -> 556\n    28 -> 707\n    29 -> 831\n    30 -> 924\n    _ -> 981\n  }\n}\n\nfn unit_sin(k: Int) -> Int {\n  unit_cos(k + 24)\n}\n\nfn cos_r(r: Int, i: Int, n: Int) -> Int {\n  r * unit_cos({ i % n } * 32 / n) / 1000\n}\n\nfn sin_r(r: Int, i: Int, n: Int) -> Int {\n  r * unit_sin({ i % n } * 32 / n) / 1000\n}\n\nfn p3(x: Int, y: Int, z: Int) -> Point {\n  let yk = view_yaw()\n  let pk = view_pitch()\n  let cy = unit_cos(yk)\n  let sy = unit_sin(yk)\n  let cp = unit_cos(pk)\n  let sp = unit_sin(pk)\n  let x1 = { x * cy + z * sy } / 1000\n  let z1 = { 0 - x * sy + z * cy } / 1000\n  let y2 = { y * cp - z1 * sp } / 1000\n  let z2 = { y * sp + z1 * cp } / 1000\n  Point(x1 + z2 / 2, y2 - z2 / 3)\n}\n\nfn p4(x: Int, y: Int, z: Int, w: Int) -> Point {\n  let yk = view_yaw()\n  let pk = view_pitch()\n  let cy = unit_cos(yk)\n  let sy = unit_sin(yk)\n  let cp = unit_cos(pk)\n  let sp = unit_sin(pk)\n  let x1 = { x * cy + w * sy } / 1000\n  let w1 = { 0 - x * sy + w * cy } / 1000\n  let y1 = { y * cp - w1 * sp } / 1000\n  let w2 = { y * sp + w1 * cp } / 1000\n  Point(x1 + z / 2 + w2 / 2, y1 - z / 3 - w2 / 2)\n}\n\nfn seg(a: Point, b: Point, t: Int, thick: Int) -> Path {\n  Path(Line(a, b), t, t + 2, thick)\n}\n\nfn square_frame(s: Int, t: Int) -> List(Path) {\n  let a = Point(0 - s, 0 - s)\n  let b = Point(s, 0 - s)\n  let c = Point(s, s)\n  let d = Point(0 - s, s)\n  [seg(a, b, t, 1), seg(b, c, t, 1), seg(c, d, t, 1), seg(d, a, t, 1)]\n}\n\nfn cube_frame(s: Int, t: Int) -> List(Path) {\n  [\n    seg(p3(0 - s, 0 - s, 0 - s), p3(0 - s, 0 - s, s), t, 1),\n    seg(p3(0 - s, 0 - s, 0 - s), p3(0 - s, s, 0 - s), t, 1),\n    seg(p3(0 - s, 0 - s, 0 - s), p3(s, 0 - s, 0 - s), t, 1),\n    seg(p3(0 - s, 0 - s, s), p3(0 - s, s, s), t, 1),\n    seg(p3(0 - s, 0 - s, s), p3(s, 0 - s, s), t, 1),\n    seg(p3(0 - s, s, 0 - s), p3(0 - s, s, s), t, 1),\n    seg(p3(0 - s, s, 0 - s), p3(s, s, 0 - s), t, 1),\n    seg(p3(s, 0 - s, 0 - s), p3(s, 0 - s, s), t, 1),\n    seg(p3(s, 0 - s, 0 - s), p3(s, s, 0 - s), t, 1),\n    seg(p3(0 - s, s, s), p3(s, s, s), t, 1),\n    seg(p3(s, 0 - s, s), p3(s, s, s), t, 1),\n    seg(p3(s, s, 0 - s), p3(s, s, s), t, 1),\n  ]\n}\n\nfn tesseract_frame(s: Int, t: Int) -> List(Path) {\n  let w0 = 0 - s\n  let w1 = s\n  list.flatten([\n    cube_slice(s, w0, t, 1),\n    cube_slice(s, w1, t, 7),\n    [\n      seg(p4(0 - s, 0 - s, 0 - s, w0), p4(0 - s, 0 - s, 0 - s, w1), t, 5),\n      seg(p4(s, 0 - s, 0 - s, w0), p4(s, 0 - s, 0 - s, w1), t, 5),\n      seg(p4(0 - s, s, 0 - s, w0), p4(0 - s, s, 0 - s, w1), t, 5),\n      seg(p4(s, s, 0 - s, w0), p4(s, s, 0 - s, w1), t, 5),\n    ],\n  ])\n}\n\nfn cube_slice(s: Int, w: Int, t: Int, thick: Int) -> List(Path) {\n  [\n    seg(p4(0 - s, 0 - s, 0 - s, w), p4(0 - s, 0 - s, s, w), t, thick),\n    seg(p4(0 - s, 0 - s, 0 - s, w), p4(0 - s, s, 0 - s, w), t, thick),\n    seg(p4(0 - s, 0 - s, 0 - s, w), p4(s, 0 - s, 0 - s, w), t, thick),\n    seg(p4(0 - s, 0 - s, s, w), p4(0 - s, s, s, w), t, thick),\n    seg(p4(0 - s, 0 - s, s, w), p4(s, 0 - s, s, w), t, thick),\n    seg(p4(0 - s, s, 0 - s, w), p4(0 - s, s, s, w), t, thick),\n    seg(p4(0 - s, s, 0 - s, w), p4(s, s, 0 - s, w), t, thick),\n    seg(p4(s, 0 - s, 0 - s, w), p4(s, 0 - s, s, w), t, thick),\n    seg(p4(s, 0 - s, 0 - s, w), p4(s, s, 0 - s, w), t, thick),\n    seg(p4(0 - s, s, s, w), p4(s, s, s, w), t, thick),\n    seg(p4(s, 0 - s, s, w), p4(s, s, s, w), t, thick),\n    seg(p4(s, s, 0 - s, w), p4(s, s, s, w), t, thick),\n  ]\n}\n\nfn axis(t: Int) -> List(Path) {\n  [\n    seg(Point(-400, 0), Point(400, 0), t, 1),\n    seg(Point(0, -400), Point(0, 400), t, 1),\n  ]\n}\n\nfn glyph_f(p: Point, s: Int, t: Int) -> List(Path) {\n  [\n    seg(Point(p.x, p.y + s), Point(p.x, p.y - s), t, 3),\n    seg(Point(p.x, p.y - s), Point(p.x + s, p.y - s), t, 3),\n    seg(Point(p.x, p.y), Point(p.x + s * 2 / 3, p.y), t, 3),\n  ]\n}\n\nfn glyph_e(p: Point, s: Int, t: Int) -> List(Path) {\n  [\n    seg(Point(p.x + s, p.y - s), Point(p.x, p.y - s), t, 3),\n    seg(Point(p.x, p.y - s), Point(p.x, p.y + s), t, 3),\n    seg(Point(p.x, p.y + s), Point(p.x + s, p.y + s), t, 3),\n    seg(Point(p.x, p.y), Point(p.x + s * 2 / 3, p.y), t, 3),\n  ]\n}\n\nfn glyph_k(p: Point, s: Int, t: Int) -> List(Path) {\n  [\n    seg(Point(p.x, p.y - s), Point(p.x, p.y + s), t, 3),\n    seg(Point(p.x, p.y), Point(p.x + s, p.y - s), t, 3),\n    seg(Point(p.x, p.y), Point(p.x + s, p.y + s), t, 3),\n  ]\n}\n\nfn glyph_m(p: Point, s: Int, t: Int) -> List(Path) {\n  [\n    seg(Point(p.x, p.y + s), Point(p.x, p.y - s), t, 3),\n    seg(Point(p.x, p.y - s), Point(p.x + s / 2, p.y), t, 3),\n    seg(Point(p.x + s / 2, p.y), Point(p.x + s, p.y - s), t, 3),\n    seg(Point(p.x + s, p.y - s), Point(p.x + s, p.y + s), t, 3),\n  ]\n}\n\nfn wave_y(x: Int, amp: Int, phase: Int) -> Int {\n  amp * unit_cos({ x / 40 + phase } % 32) / 1000\n}\n\nfn graph_wave(xmin: Int, xmax: Int, step: Int, amp: Int, phase: Int, t0: Int, thick: Int) -> List(Path) {\n  case xmin >= xmax {\n    True -> []\n    False -> {\n      let a = Point(xmin, wave_y(xmin, amp, phase))\n      let b = Point(xmin + step, wave_y(xmin + step, amp, phase))\n      [seg(a, b, t0 + xmin / 30, thick), ..graph_wave(xmin + step, xmax, step, amp, phase, t0, thick)]\n    }\n  }\n}\n\nfn graph_wave3(xmin: Int, xmax: Int, step: Int, amp: Int, phase: Int, z: Int, t0: Int, thick: Int) -> List(Path) {\n  case xmin >= xmax {\n    True -> []\n    False -> {\n      let a = p3(xmin, wave_y(xmin, amp, phase), z)\n      let b = p3(xmin + step, wave_y(xmin + step, amp, phase), z)\n      [seg(a, b, t0 + xmin / 30, thick), ..graph_wave3(xmin + step, xmax, step, amp, phase, z, t0, thick)]\n    }\n  }\n}\n\nfn graph_wave4(xmin: Int, xmax: Int, step: Int, amp: Int, phase: Int, w: Int, t0: Int, thick: Int) -> List(Path) {\n  case xmin >= xmax {\n    True -> []\n    False -> {\n      let a = p4(xmin, wave_y(xmin, amp, phase), 0, w)\n      let b = p4(xmin + step, wave_y(xmin + step, amp, phase), 0, w)\n      [seg(a, b, t0 + xmin / 30, thick), ..graph_wave4(xmin + step, xmax, step, amp, phase, w, t0, thick)]\n    }\n  }\n}\n\n/// Thick highlight clipped exactly to the δ-neighborhood (x0−δ, x0+δ).\n/// Walks the family lattice and lerps endpoints onto the polyline so the\n/// green arc sits on the curve and stops at the δ markers (also under orbit).\nfn graph_wave_win(xmin: Int, xmax: Int, step: Int, amp: Int, phase: Int, t0: Int, thick: Int, x0: Int, delta: Int) -> List(Path) {\n  case xmin >= xmax {\n    True -> []\n    False -> {\n      let x1 = xmin + step\n      let rest = graph_wave_win(x1, xmax, step, amp, phase, t0, thick, x0, delta)\n      let y_l = wave_y(xmin, amp, phase)\n      let y_r = wave_y(x1, amp, phase)\n      list.append(clip_seg2(xmin, y_l, x1, y_r, x0, delta, t0 + xmin / 30, thick), rest)\n    }\n  }\n}\n\nfn graph_wave3_win(xmin: Int, xmax: Int, step: Int, amp: Int, phase: Int, z: Int, t0: Int, thick: Int, x0: Int, delta: Int) -> List(Path) {\n  case xmin >= xmax {\n    True -> []\n    False -> {\n      let x1 = xmin + step\n      let rest = graph_wave3_win(x1, xmax, step, amp, phase, z, t0, thick, x0, delta)\n      let y_l = wave_y(xmin, amp, phase)\n      let y_r = wave_y(x1, amp, phase)\n      list.append(clip_seg3(xmin, y_l, x1, y_r, z, x0, delta, t0 + xmin / 30, thick), rest)\n    }\n  }\n}\n\nfn graph_wave4_win(xmin: Int, xmax: Int, step: Int, amp: Int, phase: Int, w: Int, t0: Int, thick: Int, x0: Int, delta: Int) -> List(Path) {\n  case xmin >= xmax {\n    True -> []\n    False -> {\n      let x1 = xmin + step\n      let rest = graph_wave4_win(x1, xmax, step, amp, phase, w, t0, thick, x0, delta)\n      let y_l = wave_y(xmin, amp, phase)\n      let y_r = wave_y(x1, amp, phase)\n      list.append(clip_seg4(xmin, y_l, x1, y_r, w, x0, delta, t0 + xmin / 30, thick), rest)\n    }\n  }\n}\n\nfn imin(a: Int, b: Int) -> Int {\n  case a < b {\n    True -> a\n    False -> b\n  }\n}\n\nfn imax(a: Int, b: Int) -> Int {\n  case a > b {\n    True -> a\n    False -> b\n  }\n}\n\nfn lerp_y(x_l: Int, y_l: Int, x_r: Int, y_r: Int, x: Int) -> Int {\n  let d = x_r - x_l\n  case d {\n    0 -> y_l\n    _ -> y_l + { y_r - y_l } * { x - x_l } / d\n  }\n}\n\nfn clip_seg2(x_l: Int, y_l: Int, x_r: Int, y_r: Int, x0: Int, delta: Int, t: Int, thick: Int) -> List(Path) {\n  let lo = x0 - delta\n  let hi = x0 + delta\n  let a = imax(x_l, lo)\n  let b = imin(x_r, hi)\n  case a < b {\n    True -> {\n      let ya = lerp_y(x_l, y_l, x_r, y_r, a)\n      let yb = lerp_y(x_l, y_l, x_r, y_r, b)\n      [seg(Point(a, ya), Point(b, yb), t, thick)]\n    }\n    False -> []\n  }\n}\n\nfn clip_seg3(x_l: Int, y_l: Int, x_r: Int, y_r: Int, z: Int, x0: Int, delta: Int, t: Int, thick: Int) -> List(Path) {\n  let lo = x0 - delta\n  let hi = x0 + delta\n  let a = imax(x_l, lo)\n  let b = imin(x_r, hi)\n  case a < b {\n    True -> {\n      let ya = lerp_y(x_l, y_l, x_r, y_r, a)\n      let yb = lerp_y(x_l, y_l, x_r, y_r, b)\n      [seg(p3(a, ya, z), p3(b, yb, z), t, thick)]\n    }\n    False -> []\n  }\n}\n\nfn clip_seg4(x_l: Int, y_l: Int, x_r: Int, y_r: Int, w: Int, x0: Int, delta: Int, t: Int, thick: Int) -> List(Path) {\n  let lo = x0 - delta\n  let hi = x0 + delta\n  let a = imax(x_l, lo)\n  let b = imin(x_r, hi)\n  case a < b {\n    True -> {\n      let ya = lerp_y(x_l, y_l, x_r, y_r, a)\n      let yb = lerp_y(x_l, y_l, x_r, y_r, b)\n      [seg(p4(a, ya, 0, w), p4(b, yb, 0, w), t, thick)]\n    }\n    False -> []\n  }\n}\n\nfn tube2(xmin: Int, xmax: Int, amp: Int, phase: Int, eps: Int, t: Int) -> List(Path) {\n  list.append(\n    graph_wave(xmin, xmax, 40, amp + eps, phase, t, 2),\n    graph_wave(xmin, xmax, 40, amp - eps, phase, t + 1, 2),\n  )\n}\n\nfn delta_window(x: Int, delta: Int, t: Int) -> List(Path) {\n  [\n    seg(Point(x - delta, -20), Point(x - delta, 20), t, 6),\n    seg(Point(x + delta, -20), Point(x + delta, 20), t, 6),\n    seg(Point(x - delta, 0), Point(x + delta, 0), t, 6),\n  ]\n}\n\n/// Snap down to a multiple of step (correct for negatives; x/step truncates toward 0).\nfn snap_down(x: Int, step: Int) -> Int {\n  case x >= 0 {\n    True -> x / step * step\n    False -> 0 - { 0 - x + step - 1 } / step * step\n  }\n}\n\nfn mark(p: Point, t: Int) -> List(Path) {\n  [\n    seg(Point(p.x - 6, p.y - 6), Point(p.x + 6, p.y + 6), t, 4),\n    seg(Point(p.x - 6, p.y + 6), Point(p.x + 6, p.y - 6), t, 4),\n  ]\n}\n\nfn mark3(x: Int, y: Int, z: Int, t: Int) -> List(Path) {\n  [\n    seg(p3(x - 6, y - 6, z), p3(x + 6, y + 6, z), t, 4),\n    seg(p3(x - 6, y + 6, z), p3(x + 6, y - 6, z), t, 4),\n  ]\n}\n\nfn mark4(x: Int, y: Int, w: Int, t: Int) -> List(Path) {\n  [\n    seg(p4(x - 6, y - 6, 0, w), p4(x + 6, y + 6, 0, w), t, 4),\n    seg(p4(x - 6, y + 6, 0, w), p4(x + 6, y - 6, 0, w), t, 4),\n  ]\n}\n\nfn iabs(n: Int) -> Int {\n  case n < 0 {\n    True -> 0 - n\n    False -> n\n  }\n}\n\n/// Tent spike on baseline `base`, peaking at `peak` — counterexample curve.\nfn spike_y(x: Int, peak: Int, half: Int, height: Int, base: Int) -> Int {\n  let d = iabs(x - peak)\n  case d < half {\n    True -> base + height * { half - d } / half\n    False -> base\n  }\n}\n\nfn graph_spike(xmin: Int, xmax: Int, step: Int, peak: Int, half: Int, height: Int, base: Int, t0: Int, thick: Int) -> List(Path) {\n  case xmin >= xmax {\n    True -> []\n    False -> {\n      let x1 = xmin + step\n      let a = Point(xmin, spike_y(xmin, peak, half, height, base))\n      let b = Point(x1, spike_y(x1, peak, half, height, base))\n      [seg(a, b, t0 + xmin / 30, thick), ..graph_spike(x1, xmax, step, peak, half, height, base, t0, thick)]\n    }\n  }\n}\n\nfn graph_spike3(xmin: Int, xmax: Int, step: Int, peak: Int, half: Int, height: Int, base: Int, z: Int, t0: Int, thick: Int) -> List(Path) {\n  case xmin >= xmax {\n    True -> []\n    False -> {\n      let x1 = xmin + step\n      let a = p3(xmin, spike_y(xmin, peak, half, height, base), z)\n      let b = p3(x1, spike_y(x1, peak, half, height, base), z)\n      [seg(a, b, t0 + xmin / 30, thick), ..graph_spike3(x1, xmax, step, peak, half, height, base, z, t0, thick)]\n    }\n  }\n}\n\nfn graph_spike4(xmin: Int, xmax: Int, step: Int, peak: Int, half: Int, height: Int, base: Int, w: Int, t0: Int, thick: Int) -> List(Path) {\n  case xmin >= xmax {\n    True -> []\n    False -> {\n      let x1 = xmin + step\n      let a = p4(xmin, spike_y(xmin, peak, half, height, base), 0, w)\n      let b = p4(x1, spike_y(x1, peak, half, height, base), 0, w)\n      [seg(a, b, t0 + xmin / 30, thick), ..graph_spike4(x1, xmax, step, peak, half, height, base, w, t0, thick)]\n    }\n  }\n}\n\nfn violates(y: Int, y0: Int, eps: Int) -> Bool {\n  case iabs(y - y0) >= eps {\n    True -> True\n    False -> False\n  }\n}\n\n/// Inside the δ-window: red (8) where the spike leaves f(x₀)±ε.\nfn spike_fail_win(xmin: Int, xmax: Int, step: Int, peak: Int, half: Int, height: Int, base: Int, t0: Int, x0: Int, delta: Int, y0: Int, eps: Int) -> List(Path) {\n  case xmin >= xmax {\n    True -> []\n    False -> {\n      let x1 = xmin + step\n      let rest = spike_fail_win(x1, xmax, step, peak, half, height, base, t0, x0, delta, y0, eps)\n      let y_l = spike_y(xmin, peak, half, height, base)\n      let y_r = spike_y(x1, peak, half, height, base)\n      list.append(clip_fail2(xmin, y_l, x1, y_r, x0, delta, y0, eps, t0 + xmin / 30), rest)\n    }\n  }\n}\n\nfn spike_fail_win3(xmin: Int, xmax: Int, step: Int, peak: Int, half: Int, height: Int, base: Int, z: Int, t0: Int, x0: Int, delta: Int, y0: Int, eps: Int) -> List(Path) {\n  case xmin >= xmax {\n    True -> []\n    False -> {\n      let x1 = xmin + step\n      let rest = spike_fail_win3(x1, xmax, step, peak, half, height, base, z, t0, x0, delta, y0, eps)\n      let y_l = spike_y(xmin, peak, half, height, base)\n      let y_r = spike_y(x1, peak, half, height, base)\n      list.append(clip_fail3(xmin, y_l, x1, y_r, z, x0, delta, y0, eps, t0 + xmin / 30), rest)\n    }\n  }\n}\n\nfn spike_fail_win4(xmin: Int, xmax: Int, step: Int, peak: Int, half: Int, height: Int, base: Int, w: Int, t0: Int, x0: Int, delta: Int, y0: Int, eps: Int) -> List(Path) {\n  case xmin >= xmax {\n    True -> []\n    False -> {\n      let x1 = xmin + step\n      let rest = spike_fail_win4(x1, xmax, step, peak, half, height, base, w, t0, x0, delta, y0, eps)\n      let y_l = spike_y(xmin, peak, half, height, base)\n      let y_r = spike_y(x1, peak, half, height, base)\n      list.append(clip_fail4(xmin, y_l, x1, y_r, w, x0, delta, y0, eps, t0 + xmin / 30), rest)\n    }\n  }\n}\n\nfn clip_fail2(x_l: Int, y_l: Int, x_r: Int, y_r: Int, x0: Int, delta: Int, y0: Int, eps: Int, t: Int) -> List(Path) {\n  let lo = x0 - delta\n  let hi = x0 + delta\n  let a = imax(x_l, lo)\n  let b = imin(x_r, hi)\n  case a < b {\n    True -> {\n      let ya = lerp_y(x_l, y_l, x_r, y_r, a)\n      let yb = lerp_y(x_l, y_l, x_r, y_r, b)\n      let thick = case violates(ya, y0, eps) {\n        True -> 8\n        False -> case violates(yb, y0, eps) {\n          True -> 8\n          False -> 5\n        }\n      }\n      case thick {\n        8 -> [seg(Point(a, ya), Point(b, yb), t, 8)]\n        _ -> []\n      }\n    }\n    False -> []\n  }\n}\n\nfn clip_fail3(x_l: Int, y_l: Int, x_r: Int, y_r: Int, z: Int, x0: Int, delta: Int, y0: Int, eps: Int, t: Int) -> List(Path) {\n  let lo = x0 - delta\n  let hi = x0 + delta\n  let a = imax(x_l, lo)\n  let b = imin(x_r, hi)\n  case a < b {\n    True -> {\n      let ya = lerp_y(x_l, y_l, x_r, y_r, a)\n      let yb = lerp_y(x_l, y_l, x_r, y_r, b)\n      case case violates(ya, y0, eps) {\n        True -> True\n        False -> violates(yb, y0, eps)\n      } {\n        True -> [seg(p3(a, ya, z), p3(b, yb, z), t, 8)]\n        False -> []\n      }\n    }\n    False -> []\n  }\n}\n\nfn clip_fail4(x_l: Int, y_l: Int, x_r: Int, y_r: Int, w: Int, x0: Int, delta: Int, y0: Int, eps: Int, t: Int) -> List(Path) {\n  let lo = x0 - delta\n  let hi = x0 + delta\n  let a = imax(x_l, lo)\n  let b = imin(x_r, hi)\n  case a < b {\n    True -> {\n      let ya = lerp_y(x_l, y_l, x_r, y_r, a)\n      let yb = lerp_y(x_l, y_l, x_r, y_r, b)\n      case case violates(ya, y0, eps) {\n        True -> True\n        False -> violates(yb, y0, eps)\n      } {\n        True -> [seg(p4(a, ya, 0, w), p4(b, yb, 0, w), t, 8)]\n        False -> []\n      }\n    }\n    False -> []\n  }\n}\n";

const aa_4d = "fn draw(shape_slider: Int) -> List(Path) {\n  let case_param = 40\n  let tight = 6 + shape_slider / 6\n  list.flatten([\n    tesseract_frame(170, 0),\n    glyph_k(Point(-420, -360), 14, 8),\n    aa_family4(0, 3, tight, 20),\n  ])\n}\n\nfn aa_family4(i: Int, n: Int, tight: Int, t0: Int) -> List(Path) {\n  case i >= n {\n    True -> []\n    False -> {\n      let w = 0 - 90 + i * 60\n      list.append(graph_wave4(-140, 140, 40, 28 + tight / 2, i * 3, w, t0 + i * 4, 2), aa_family4(i + 1, n, tight, t0))\n    }\n  }\n}\n" + geom;

const aa_3d = "fn draw(shape_slider: Int) -> List(Path) {\n  let case_param = 40\n  let tight = 8 + shape_slider / 5\n  let bound = 40 + case_param / 3\n  list.flatten([\n    cube_frame(260, 0),\n    glyph_k(Point(-400, -340), 14, 8),\n    [\n      seg(p3(-200, bound, 0), p3(200, bound, 0), 4, 6),\n      seg(p3(-200, 0 - bound, 0), p3(200, 0 - bound, 0), 6, 6),\n    ],\n    aa_family3(0, 3, tight, 20),\n  ])\n}\n\nfn aa_family3(i: Int, n: Int, tight: Int, t0: Int) -> List(Path) {\n  case i >= n {\n    True -> []\n    False -> {\n      let z = 0 - 60 + i * 40\n      list.append(graph_wave3(-180, 180, 40, 32 + tight / 2, i * 3, z, t0 + i * 4, 2), aa_family3(i + 1, n, tight, t0))\n    }\n  }\n}\n" + geom;

const aa_2d = "fn draw(shape_slider: Int) -> List(Path) {\n  let case_param = 40\n  let tight = 10 + shape_slider / 4\n  let bound = 50 + case_param / 2\n  let n = 3\n  list.flatten([\n    square_frame(420, 0),\n    axis(2),\n    [\n      seg(Point(-320, bound), Point(320, bound), 4, 6),\n      seg(Point(-320, 0 - bound), Point(320, 0 - bound), 6, 6),\n    ],\n    // M = pointwise bound; K marks the packed relatively compact family.\n    glyph_m(Point(-450, bound + 28), 14, 8),\n    glyph_k(Point(360, 0 - bound - 36), 14, 10),\n    aa_family(0, n, tight, 20),\n    glyph_f(Point(-450, -450), 14, 4),\n  ])\n}\n\nfn aa_family(i: Int, n: Int, tight: Int, t0: Int) -> List(Path) {\n  case i >= n {\n    True -> []\n    False -> list.append(graph_wave(-320, 320, 40, 40 + tight / 2, i * 4 + tight / 10, t0 + i * 4, 2), aa_family(i + 1, n, tight, t0))\n  }\n}\n" + geom;

const ucont_4d = "fn draw(shape_slider: Int) -> List(Path) {\n  let case_param = 40\n  let eps = 16 + shape_slider / 4\n  let a = case_param - 50\n  let delta = 12 + eps / 3\n  list.flatten([\n    tesseract_frame(170, 0),\n    glyph_f(Point(-420, -360), 14, 4),\n    graph_wave4(-160, 160, 40, 36, 1, 0, 6, 5),\n    uwin4(a - 80, delta, 40),\n    uwin4(a, delta, 48),\n    uwin4(a + 80, delta, 56),\n  ])\n}\n\nfn uwin4(x: Int, delta: Int, t: Int) -> List(Path) {\n  [\n    seg(p4(x - delta, -12, 0, 0), p4(x - delta, 12, 0, 0), t, 6),\n    seg(p4(x + delta, -12, 0, 0), p4(x + delta, 12, 0, 0), t + 1, 6),\n    seg(p4(x - delta, 0, 0, 0), p4(x + delta, 0, 0, 0), t + 2, 6),\n  ]\n}\n" + geom;

const ucont_3d = "fn draw(shape_slider: Int) -> List(Path) {\n  let case_param = 40\n  let eps = 20 + shape_slider / 3\n  let a = case_param - 50\n  let delta = 14 + eps / 3\n  list.flatten([\n    cube_frame(260, 0),\n    glyph_f(Point(-400, -340), 14, 4),\n    graph_wave3(-200, 200, 40, 45, 1, 0, 6, 5),\n    uwin3(a - 100, delta, 40),\n    uwin3(a, delta, 48),\n    uwin3(a + 100, delta, 56),\n  ])\n}\n\nfn uwin3(x: Int, delta: Int, t: Int) -> List(Path) {\n  [\n    seg(p3(x - delta, -14, 0), p3(x - delta, 14, 0), t, 6),\n    seg(p3(x + delta, -14, 0), p3(x + delta, 14, 0), t + 1, 6),\n    seg(p3(x - delta, 0, 0), p3(x + delta, 0, 0), t + 2, 6),\n  ]\n}\n" + geom;

const ucont_2d = "fn draw(shape_slider: Int) -> List(Path) {\n  let case_param = 40\n  let eps = 25 + shape_slider / 2\n  let a = case_param - 50\n  let delta = 16 + eps / 3\n  list.flatten([\n    square_frame(420, 0),\n    axis(2),\n    graph_wave(-320, 320, 40, 55, 1, 6, 5),\n    // Same δ at several x — the uniform-continuity point.\n    local_box(a - 160, eps, delta, 40),\n    local_box(a, eps, delta, 50),\n    local_box(a + 160, eps, delta, 60),\n    glyph_f(Point(-450, -450), 14, 4),\n    glyph_e(Point(360, wave_y(a, 55, 1) + eps + 20), 12, 80),\n  ])\n}\n\nfn local_box(x: Int, eps: Int, delta: Int, t: Int) -> List(Path) {\n  let y = wave_y(x, 55, 1)\n  list.flatten([\n    delta_window(x, delta, t),\n    [\n      seg(Point(x - delta, y - eps), Point(x + delta, y - eps), t + 2, 2),\n      seg(Point(x - delta, y + eps), Point(x + delta, y + eps), t + 3, 2),\n      seg(Point(x - delta, y - eps), Point(x - delta, y + eps), t + 3, 2),\n      seg(Point(x + delta, y - eps), Point(x + delta, y + eps), t + 3, 2),\n    ],\n  ])\n}\n" + geom;

const equi_4d = "fn draw(shape_slider: Int) -> List(Path) {\n  let case_param = 40\n  let equi = shape_slider < 50\n  let eps = 32\n  let delta = eps\n  let x0 = snap_down(case_param - 50, 40)\n  let n = 5\n  let base = 0 - 100\n  let peak = x0 + delta / 2\n  let half = delta / 2\n  let height = eps + 95\n  let w_bad = 150\n  list.flatten([\n    tesseract_frame(170, 0),\n    glyph_f(Point(-420, -360), 14, 4),\n    case equi {\n      True -> list.flatten([\n        family_full4(0, n, 6),\n        local_strips4(0, n, x0, delta, eps, 6),\n        glyph_e(p4(x0 + delta + 22, 36, 0, 0), 12, 120),\n      ])\n      False -> list.flatten([\n        family_full4(0, 3, 6),\n        [\n          seg(p4(x0 - delta, -8, 0, 0), p4(x0 - delta, 8, 0, 0), 20, 6),\n          seg(p4(x0 + delta, -8, 0, 0), p4(x0 + delta, 8, 0, 0), 21, 6),\n          seg(p4(x0 - delta, 0, 0, 0), p4(x0 + delta, 0, 0, 0), 22, 6),\n        ],\n        graph_spike4(-160, 160, 8, peak, half, height, base, w_bad, 50, 2),\n        spike_fail_win4(-160, 160, 8, peak, half, height, base, w_bad, 70, x0, delta, base, eps),\n        [\n          seg(p4(x0 - delta, -8, 0, w_bad), p4(x0 - delta, 8, 0, w_bad), 90, 6),\n          seg(p4(x0 + delta, -8, 0, w_bad), p4(x0 + delta, 8, 0, w_bad), 91, 6),\n          seg(p4(x0 - delta, 0, 0, w_bad), p4(x0 + delta, 0, 0, w_bad), 92, 6),\n          seg(p4(x0 - delta, base - eps, 0, w_bad), p4(x0 + delta, base - eps, 0, w_bad), 94, 2),\n          seg(p4(x0 - delta, base + eps, 0, w_bad), p4(x0 + delta, base + eps, 0, w_bad), 95, 2),\n          seg(p4(x0 - delta, base - eps, 0, w_bad), p4(x0 - delta, base + eps, 0, w_bad), 96, 2),\n          seg(p4(x0 + delta, base - eps, 0, w_bad), p4(x0 + delta, base + eps, 0, w_bad), 97, 2),\n        ],\n        mark4(x0, base, w_bad, 100),\n        glyph_e(p4(x0 + delta + 22, base + eps + 14, 0, w_bad), 12, 110),\n      ])\n    },\n  ])\n}\n\nfn family_full4(i: Int, n: Int, t0: Int) -> List(Path) {\n  case i >= n {\n    True -> []\n    False -> {\n      let w = 0 - 80 + i * 32\n      list.append(graph_wave4(-160, 160, 40, 20 + i * 4, 1 + i * 3, w, t0 + i * 3, 2), family_full4(i + 1, n, t0))\n    }\n  }\n}\n\nfn local_strips4(i: Int, n: Int, x0: Int, delta: Int, eps: Int, t0: Int) -> List(Path) {\n  case i >= n {\n    True -> []\n    False -> {\n      let amp = 20 + i * 4\n      let phase = 1 + i * 3\n      let w = 0 - 80 + i * 32\n      let y0 = wave_y(x0, amp, phase)\n      list.append(\n        list.flatten([\n          [\n            seg(p4(x0 - delta, -8, 0, w), p4(x0 - delta, 8, 0, w), 30 + i * 2, 6),\n            seg(p4(x0 + delta, -8, 0, w), p4(x0 + delta, 8, 0, w), 31 + i * 2, 6),\n            seg(p4(x0 - delta, 0, 0, w), p4(x0 + delta, 0, 0, w), 32 + i * 2, 6),\n            seg(p4(x0 - delta, y0 - eps, 0, w), p4(x0 + delta, y0 - eps, 0, w), 40 + i * 3, 2),\n            seg(p4(x0 - delta, y0 + eps, 0, w), p4(x0 + delta, y0 + eps, 0, w), 40 + i * 3 + 1, 2),\n          ],\n          graph_wave4_win(-160, 160, 40, amp, phase, w, t0 + i * 3, 5, x0, delta),\n          mark4(x0, y0, w, 55 + i * 2),\n        ]),\n        local_strips4(i + 1, n, x0, delta, eps, t0),\n      )\n    }\n  }\n}\n" + geom;

const equi_3d = "fn draw(shape_slider: Int) -> List(Path) {\n  let case_param = 40\n  let equi = shape_slider < 50\n  let eps = 36\n  let delta = eps\n  let x0 = snap_down(case_param - 50, 40)\n  let n = 5\n  let base = 0 - 120\n  let peak = x0 + delta / 2\n  let half = delta / 2\n  let height = eps + 110\n  let z_bad = 140\n  list.flatten([\n    cube_frame(260, 0),\n    glyph_f(Point(-400, -340), 14, 4),\n    case equi {\n      True -> list.flatten([\n        family_full3(0, n, 6),\n        local_strips3(0, n, x0, delta, eps, 6),\n        glyph_e(p3(x0 + delta + 24, 40, 0), 12, 120),\n      ])\n      False -> list.flatten([\n        family_full3(0, 3, 6),\n        [\n          seg(p3(x0 - delta, -8, 0), p3(x0 - delta, 8, 0), 20, 6),\n          seg(p3(x0 + delta, -8, 0), p3(x0 + delta, 8, 0), 21, 6),\n          seg(p3(x0 - delta, 0, 0), p3(x0 + delta, 0, 0), 22, 6),\n        ],\n        graph_spike3(-200, 200, 8, peak, half, height, base, z_bad, 50, 2),\n        spike_fail_win3(-200, 200, 8, peak, half, height, base, z_bad, 70, x0, delta, base, eps),\n        [\n          seg(p3(x0 - delta, -8, z_bad), p3(x0 - delta, 8, z_bad), 90, 6),\n          seg(p3(x0 + delta, -8, z_bad), p3(x0 + delta, 8, z_bad), 91, 6),\n          seg(p3(x0 - delta, 0, z_bad), p3(x0 + delta, 0, z_bad), 92, 6),\n          seg(p3(x0 - delta, base - eps, z_bad), p3(x0 + delta, base - eps, z_bad), 94, 2),\n          seg(p3(x0 - delta, base + eps, z_bad), p3(x0 + delta, base + eps, z_bad), 95, 2),\n          seg(p3(x0 - delta, base - eps, z_bad), p3(x0 - delta, base + eps, z_bad), 96, 2),\n          seg(p3(x0 + delta, base - eps, z_bad), p3(x0 + delta, base + eps, z_bad), 97, 2),\n        ],\n        mark3(x0, base, z_bad, 100),\n        glyph_e(p3(x0 + delta + 24, base + eps + 16, z_bad), 12, 110),\n      ])\n    },\n  ])\n}\n\nfn family_full3(i: Int, n: Int, t0: Int) -> List(Path) {\n  case i >= n {\n    True -> []\n    False -> {\n      let z = 0 - 70 + i * 28\n      list.append(graph_wave3(-200, 200, 40, 24 + i * 5, 1 + i * 3, z, t0 + i * 3, 2), family_full3(i + 1, n, t0))\n    }\n  }\n}\n\nfn local_strips3(i: Int, n: Int, x0: Int, delta: Int, eps: Int, t0: Int) -> List(Path) {\n  case i >= n {\n    True -> []\n    False -> {\n      let amp = 24 + i * 5\n      let phase = 1 + i * 3\n      let z = 0 - 70 + i * 28\n      let y0 = wave_y(x0, amp, phase)\n      list.append(\n        list.flatten([\n          [\n            seg(p3(x0 - delta, -8, z), p3(x0 - delta, 8, z), 30 + i * 2, 6),\n            seg(p3(x0 + delta, -8, z), p3(x0 + delta, 8, z), 31 + i * 2, 6),\n            seg(p3(x0 - delta, 0, z), p3(x0 + delta, 0, z), 32 + i * 2, 6),\n            seg(p3(x0 - delta, y0 - eps, z), p3(x0 + delta, y0 - eps, z), 40 + i * 3, 2),\n            seg(p3(x0 - delta, y0 + eps, z), p3(x0 + delta, y0 + eps, z), 40 + i * 3 + 1, 2),\n          ],\n          graph_wave3_win(-200, 200, 40, amp, phase, z, t0 + i * 3, 5, x0, delta),\n          mark3(x0, y0, z, 55 + i * 2),\n        ]),\n        local_strips3(i + 1, n, x0, delta, eps, t0),\n      )\n    }\n  }\n}\n" + geom;

const equi_2d = "fn draw(shape_slider: Int) -> List(Path) {\n  let case_param = 40\n  let equi = shape_slider < 50\n  let eps = 40\n  let delta = eps\n  let x0 = snap_down(case_param - 50, 40)\n  let n = 5\n  // Counterexample sits on its own baseline so it does not stack on the family.\n  let base = 0 - 170\n  let peak = x0 + delta / 2\n  let half = delta / 2\n  let height = eps + 140\n  list.flatten([\n    square_frame(420, 0),\n    axis(2),\n    glyph_f(Point(-450, -450), 14, 4),\n    case equi {\n      True -> list.flatten([\n        family_full(0, n, 6),\n        point_marker(x0, 20),\n        delta_interval(x0, delta, 30),\n        local_strips(0, n, x0, delta, eps, 6),\n        glyph_e(Point(x0 + delta + 28, wave_y(x0, 35, 2) + eps + 18), 12, 120),\n      ])\n      False -> list.flatten([\n        // Muted background family (no green clutter).\n        family_full(0, 3, 6),\n        point_marker(x0, 20),\n        delta_interval(x0, delta, 30),\n        // Whole spike on a separate baseline; red = leaves the ε-strip in δ.\n        graph_spike(-320, 320, 8, peak, half, height, base, 50, 2),\n        spike_fail_win(-320, 320, 8, peak, half, height, base, 70, x0, delta, base, eps),\n        [\n          seg(Point(x0 - delta, base - eps), Point(x0 + delta, base - eps), 90, 2),\n          seg(Point(x0 - delta, base + eps), Point(x0 + delta, base + eps), 91, 2),\n          seg(Point(x0 - delta, base - eps), Point(x0 - delta, base + eps), 92, 2),\n          seg(Point(x0 + delta, base - eps), Point(x0 + delta, base + eps), 93, 2),\n          seg(Point(-320, base), Point(320, base), 94, 1),\n        ],\n        mark(Point(x0, base), 100),\n        glyph_e(Point(x0 + delta + 28, base + eps + 18), 12, 110),\n      ])\n    },\n  ])\n}\n\nfn family_full(i: Int, n: Int, t0: Int) -> List(Path) {\n  case i >= n {\n    True -> []\n    False -> list.append(\n      graph_wave(-320, 320, 40, 28 + i * 7, 1 + i * 4, t0 + i * 3, 2),\n      family_full(i + 1, n, t0),\n    )\n  }\n}\n\nfn point_marker(x0: Int, t: Int) -> List(Path) {\n  [\n    seg(Point(x0, -12), Point(x0, 12), t, 4),\n    seg(Point(x0 - 10, 0), Point(x0 + 10, 0), t, 4),\n  ]\n}\n\nfn delta_interval(x0: Int, delta: Int, t: Int) -> List(Path) {\n  [\n    seg(Point(x0 - delta, -8), Point(x0 - delta, 8), t, 6),\n    seg(Point(x0 + delta, -8), Point(x0 + delta, 8), t, 6),\n    seg(Point(x0 - delta, 0), Point(x0 + delta, 0), t, 6),\n  ]\n}\n\nfn local_strips(i: Int, n: Int, x0: Int, delta: Int, eps: Int, t0: Int) -> List(Path) {\n  case i >= n {\n    True -> []\n    False -> {\n      let amp = 28 + i * 7\n      let phase = 1 + i * 4\n      let y0 = wave_y(x0, amp, phase)\n      list.append(\n        list.flatten([\n          [\n            seg(Point(x0 - delta, y0 - eps), Point(x0 + delta, y0 - eps), 40 + i * 3, 2),\n            seg(Point(x0 - delta, y0 + eps), Point(x0 + delta, y0 + eps), 40 + i * 3 + 1, 2),\n          ],\n          graph_wave_win(-320, 320, 40, amp, phase, t0 + i * 3, 5, x0, delta),\n          mark(Point(x0, y0), 55 + i * 2),\n        ]),\n        local_strips(i + 1, n, x0, delta, eps, t0),\n      )\n    }\n  }\n}\n" + geom;

const pw_unif_4d = "fn draw(shape_slider: Int) -> List(Path) {\n  let case_param = 40\n  let uniform = shape_slider >= 50\n  let n = 3\n  let spike = 24 + case_param / 3\n  let eps = 24\n  list.flatten([\n    tesseract_frame(180, 0),\n    glyph_f(Point(-420, -360), 14, 4),\n    graph_wave4(-180, 180, 40, 36, 0, 0, 6, 5),\n    case uniform {\n      True -> list.append(\n        graph_wave4(-180, 180, 40, 36 + eps, 0, 0, 20, 2),\n        graph_wave4(-180, 180, 40, 36 - eps, 0, 0, 22, 2),\n      )\n      False -> []\n    },\n    family4(0, n, spike, uniform),\n  ])\n}\n\nfn family4(i: Int, n: Int, spike: Int, uniform: Bool) -> List(Path) {\n  case i >= n {\n    True -> []\n    False -> {\n      let w = 0 - 120 + i * 80\n      let amp = case uniform {\n        True -> 36 + spike / { i + 8 }\n        False -> 36 + spike / { i + 2 }\n      }\n      list.append(graph_wave4(-180, 180, 40, amp, 3 + i * 2, w, 30 + i * 4, 2), family4(i + 1, n, spike, uniform))\n    }\n  }\n}\n" + geom;

const pw_unif_3d = "fn draw(shape_slider: Int) -> List(Path) {\n  let case_param = 40\n  let uniform = shape_slider >= 50\n  let n = 3\n  let spike = 30 + case_param / 2\n  let eps = 28\n  list.flatten([\n    cube_frame(260, 0),\n    glyph_f(Point(-400, -340), 14, 4),\n    graph_wave3(-220, 220, 40, 40, 0, 0, 6, 5),\n    case uniform {\n      True -> list.append(\n        graph_wave3(-220, 220, 40, 40 + eps, 0, 0, 20, 2),\n        graph_wave3(-220, 220, 40, 40 - eps, 0, 0, 22, 2),\n      )\n      False -> []\n    },\n    family3(0, n, spike, uniform),\n  ])\n}\n\nfn family3(i: Int, n: Int, spike: Int, uniform: Bool) -> List(Path) {\n  case i >= n {\n    True -> []\n    False -> {\n      let z = 0 - 80 + i * 50\n      let amp = case uniform {\n        True -> 40 + spike / { i + 8 }\n        False -> 40 + spike / { i + 2 }\n      }\n      list.append(graph_wave3(-220, 220, 40, amp, 4 + i * 2, z, 30 + i * 4, 2), family3(i + 1, n, spike, uniform))\n    }\n  }\n}\n" + geom;

const pw_unif_2d = "fn draw(shape_slider: Int) -> List(Path) {\n  let case_param = 40\n  let uniform = shape_slider >= 50\n  let n = 3\n  let spike = 40 + case_param\n  let eps = 35\n  list.flatten([\n    square_frame(420, 0),\n    axis(2),\n    glyph_f(Point(-450, -450), 14, 4),\n    graph_wave(-320, 320, 40, 40, 0, 6, 5),\n    case uniform {\n      True -> list.append(tube2(-320, 320, 40, 0, eps, 20), glyph_e(Point(380, 40 + eps + 20), 12, 40))\n      False -> []\n    },\n    family2(0, n, spike, uniform),\n  ])\n}\n\nfn family2(i: Int, n: Int, spike: Int, uniform: Bool) -> List(Path) {\n  case i >= n {\n    True -> []\n    False -> {\n      let phase = 4 + i * 3\n      // Pointwise: tall spikes allowed. Uniform: stay inside the ε-tube.\n      let amp = case uniform {\n        True -> 40 + spike / { i + 8 }\n        False -> 40 + spike / { i + 2 }\n      }\n      list.append(graph_wave(-320, 320, 40, amp, phase, 50 + i * 4, 2), family2(i + 1, n, spike, uniform))\n    }\n  }\n}\n" + geom;

/**
 * Built-in function-space drawings, in picker order.
 */
export const concepts = /* @__PURE__ */ listPrepend(
  /* @__PURE__ */ new Concept(
    "fs_pointwise_uniform",
    "Pointwise vs uniform",
    "pointwise / uniform",
    "spike width",
    "fₙ → f pointwise: for each fixed x, fₙ(x) → f(x). Uniform: ‖fₙ − f‖_∞ → 0 — the whole graph sits in an ε-tube around f. Switch modes; case controls the spike that breaks uniformity.",
    /* @__PURE__ */ listPrepend(
      /* @__PURE__ */ new LegendEntry("f", "limit function"),
      listPrepend(
        /* @__PURE__ */ new LegendEntry("fₙ", "approximating functions"),
        listPrepend(
          /* @__PURE__ */ new LegendEntry("ε", "uniform tube (uniform mode)"),
          $List$Empty$const,
        ),
      ),
    ),
    pw_unif_2d,
    pw_unif_3d,
    pw_unif_4d,
  ),
  listPrepend(
    /* @__PURE__ */ new Concept(
      "fs_equicontinuity",
      "Equicontinuity",
      "equicontinuous",
      "which x₀",
      "Family F is equicontinuous at x₀ if one δ(ε) works for every f ∈ F: |x − x₀| < δ ⇒ |f(x) − f(x₀)| < ε. Switch to 'fails' to add a spike that leaves f(x₀)±ε inside the same δ-window — that arc is red. Case moves x₀; green = stays in bound, red = breaks equicontinuity.",
      /* @__PURE__ */ listPrepend(
        /* @__PURE__ */ new LegendEntry("x₀", "sample point"),
        listPrepend(
          /* @__PURE__ */ new LegendEntry("F", "family of graphs"),
          listPrepend(
            /* @__PURE__ */ new LegendEntry("δ", "common window around x₀"),
            listPrepend(
              /* @__PURE__ */ new LegendEntry(
                "ε",
                "vertical allowance about f(x₀)",
              ),
              listPrepend(
                /* @__PURE__ */ new LegendEntry(
                  "red",
                  "where |f(x)−f(x₀)| ≥ ε inside δ",
                ),
                $List$Empty$const,
              ),
            ),
          ),
        ),
      ),
      equi_2d,
      equi_3d,
      equi_4d,
    ),
    listPrepend(
      /* @__PURE__ */ new Concept(
        "fs_uniform_cont",
        "Uniform continuity",
        "ε height",
        "anchor point",
        "f is uniformly continuous if one δ(ε) works at every x — not just at a single a. The same δ-window is drawn at several sample points; each local ε-box must contain the graph over that window.",
        /* @__PURE__ */ listPrepend(
          /* @__PURE__ */ new LegendEntry("f", "continuous function"),
          listPrepend(
            /* @__PURE__ */ new LegendEntry("ε", "output tolerance"),
            listPrepend(
              /* @__PURE__ */ new LegendEntry("δ", "one input window for all x"),
              $List$Empty$const,
            ),
          ),
        ),
        ucont_2d,
        ucont_3d,
        ucont_4d,
      ),
      listPrepend(
        /* @__PURE__ */ new Concept(
          "fs_arzela_ascoli",
          "Arzelà–Ascoli",
          "modulus tightness",
          "bound M",
          "Arzelà–Ascoli: a pointwise-bounded and equicontinuous family in C(X) is relatively compact. Horizontal lines are the bound ±M; tightening the modulus packs the graphs into a compact K ⊂ C(X).",
          /* @__PURE__ */ listPrepend(
            /* @__PURE__ */ new LegendEntry(
              "F",
              "bounded equicontinuous family",
            ),
            listPrepend(
              /* @__PURE__ */ new LegendEntry("M", "pointwise bound"),
              listPrepend(
                /* @__PURE__ */ new LegendEntry(
                  "K",
                  "relatively compact in C(X)",
                ),
                $List$Empty$const,
              ),
            ),
          ),
          aa_2d,
          aa_3d,
          aa_4d,
        ),
        $List$Empty$const,
      ),
    ),
  ),
);

/**
 * Sentinel value for the drawing dropdown's function-spaces entry.
 */
export const drawing_option = "function_spaces";

function euclid_source(concept, dim) {
  if (dim instanceof Dim2) {
    return concept.source_2d;
  } else if (dim instanceof Dim3) {
    return concept.source_3d;
  } else {
    return concept.source_4d;
  }
}

/**
 * Source with case_param sentinel; live case is injected at eval time.
 */
export function source_for(concept, dim, _) {
  return euclid_source(concept, dim);
}

export function library_entries() {
  return $list.map(
    concepts,
    (c) => { return [c.name, source_for(c, Dimension$Dim2$const, 40)]; },
  );
}

export function find(name) {
  let $ = $list.find(concepts, (c) => { return c.name === name; });
  if ($ instanceof Ok) {
    let c = $[0];
    return new Some(c);
  } else {
    return Option$None$const;
  }
}

export function is_concept(name) {
  let $ = find(name);
  if ($ instanceof Some) {
    return true;
  } else {
    return false;
  }
}

export function default_concept() {
  let $ = concepts;
  if ($ instanceof $Empty) {
    return new Concept(
      "fs_equicontinuity",
      "Equicontinuity",
      "ε modulus",
      "family size",
      "",
      $List$Empty$const,
      equi_2d,
      equi_3d,
      equi_4d,
    );
  } else {
    let c = $.head;
    return c;
  }
}

/**
 * Primary shape control — binary where the idea is on/off.
 */
export function shape_control(concept) {
  let $ = concept.name;
  if ($ === "fs_pointwise_uniform") {
    return new $topology.Binary("pointwise", "uniform");
  } else if ($ === "fs_equicontinuity") {
    return new $topology.Binary("equicontinuous", "fails");
  } else {
    return new $topology.Continuous(concept.slider_label);
  }
}

export function uses_switch(concept) {
  let $ = shape_control(concept);
  if ($ instanceof $topology.Continuous) {
    return false;
  } else {
    return true;
  }
}
