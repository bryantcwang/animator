//# sourceMappingURL=topology.mjs.map
import * as $int from "../gleam_stdlib/gleam/int.mjs";
import * as $list from "../gleam_stdlib/gleam/list.mjs";
import * as $option from "../gleam_stdlib/gleam/option.mjs";
import { Some, Option$None$const } from "../gleam_stdlib/gleam/option.mjs";
import * as $string from "../gleam_stdlib/gleam/string.mjs";
import {
  Ok,
  Empty as $Empty,
  List$Empty$const as $List$Empty$const,
  prepend as listPrepend,
  CustomType as $CustomType,
  divideInt,
} from "./gleam.mjs";
import * as $topology_metrics from "./topology_metrics.mjs";

export class Dim2 extends $CustomType {}
export const Dimension$Dim2$const = new Dim2();
export const Dimension$Dim2 = () => Dimension$Dim2$const;
export const Dimension$isDim2 = (value) => value instanceof Dim2;

export class Dim3 extends $CustomType {}
export const Dimension$Dim3$const = new Dim3();
export const Dimension$Dim3 = () => Dimension$Dim3$const;
export const Dimension$isDim3 = (value) => value instanceof Dim3;

export class Dim4 extends $CustomType {}
export const Dimension$Dim4$const = new Dim4();
export const Dimension$Dim4 = () => Dimension$Dim4$const;
export const Dimension$isDim4 = (value) => value instanceof Dim4;

export class Euclidean extends $CustomType {}
export const Metric$Euclidean$const = new Euclidean();
export const Metric$Euclidean = () => Metric$Euclidean$const;
export const Metric$isEuclidean = (value) => value instanceof Euclidean;

export class Discrete extends $CustomType {}
export const Metric$Discrete$const = new Discrete();
export const Metric$Discrete = () => Metric$Discrete$const;
export const Metric$isDiscrete = (value) => value instanceof Discrete;

export class Hausdorff extends $CustomType {}
export const Metric$Hausdorff$const = new Hausdorff();
export const Metric$Hausdorff = () => Metric$Hausdorff$const;
export const Metric$isHausdorff = (value) => value instanceof Hausdorff;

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

export class Continuous extends $CustomType {
  constructor(label) {
    super();
    this.label = label;
  }
}
export const ShapeControl$Continuous = (label) => new Continuous(label);
export const ShapeControl$isContinuous = (value) => value instanceof Continuous;
export const ShapeControl$Continuous$label = (value) => value.label;
export const ShapeControl$Continuous$0 = (value) => value.label;

export class Binary extends $CustomType {
  constructor(off_label, on_label) {
    super();
    this.off_label = off_label;
    this.on_label = on_label;
  }
}
export const ShapeControl$Binary = (off_label, on_label) =>
  new Binary(off_label, on_label);
export const ShapeControl$isBinary = (value) => value instanceof Binary;
export const ShapeControl$Binary$off_label = (value) => value.off_label;
export const ShapeControl$Binary$0 = (value) => value.off_label;
export const ShapeControl$Binary$on_label = (value) => value.on_label;
export const ShapeControl$Binary$1 = (value) => value.on_label;

export class Hidden extends $CustomType {}
export const ShapeControl$Hidden$const = new Hidden();
export const ShapeControl$Hidden = () => ShapeControl$Hidden$const;
export const ShapeControl$isHidden = (value) => value instanceof Hidden;

const case_sentinel = "let case_param = 40";

const geom = "\nfn circle(c: Point, r: Int, t0: Int, thick: Int) -> List(Path) {\n  ring2(c, r, 0, 32, t0, thick)\n}\n\nfn ring2(c: Point, r: Int, i: Int, n: Int, t0: Int, thick: Int) -> List(Path) {\n  case i >= n {\n    True -> []\n    False -> {\n      let a = Point(c.x + cos_r(r, i, n), c.y + sin_r(r, i, n))\n      let b = Point(c.x + cos_r(r, i + 1, n), c.y + sin_r(r, i + 1, n))\n      [Path(Line(a, b), t0, t0 + 2, thick), ..ring2(c, r, i + 1, n, t0, thick)]\n    }\n  }\n}\n\nfn cos_r(r: Int, i: Int, n: Int) -> Int {\n  r * unit_cos({ i % n } * 32 / n) / 1000\n}\n\nfn sin_r(r: Int, i: Int, n: Int) -> Int {\n  r * unit_sin({ i % n } * 32 / n) / 1000\n}\n\nfn unit_cos(k: Int) -> Int {\n  let i = k % 32\n  case i {\n    0 -> 1000\n    1 -> 981\n    2 -> 924\n    3 -> 831\n    4 -> 707\n    5 -> 556\n    6 -> 383\n    7 -> 195\n    8 -> 0\n    9 -> 0 - 195\n    10 -> 0 - 383\n    11 -> 0 - 556\n    12 -> 0 - 707\n    13 -> 0 - 831\n    14 -> 0 - 924\n    15 -> 0 - 981\n    16 -> 0 - 1000\n    17 -> 0 - 981\n    18 -> 0 - 924\n    19 -> 0 - 831\n    20 -> 0 - 707\n    21 -> 0 - 556\n    22 -> 0 - 383\n    23 -> 0 - 195\n    24 -> 0\n    25 -> 195\n    26 -> 383\n    27 -> 556\n    28 -> 707\n    29 -> 831\n    30 -> 924\n    _ -> 981\n  }\n}\n\nfn unit_sin(k: Int) -> Int {\n  unit_cos(k + 24)\n}\n\nfn view_yaw() -> Int { 0 }\n\nfn view_pitch() -> Int { 0 }\n\nfn p3(x: Int, y: Int, z: Int) -> Point {\n  let yk = view_yaw()\n  let pk = view_pitch()\n  let cy = unit_cos(yk)\n  let sy = unit_sin(yk)\n  let cp = unit_cos(pk)\n  let sp = unit_sin(pk)\n  let x1 = { x * cy + z * sy } / 1000\n  let z1 = { 0 - x * sy + z * cy } / 1000\n  let y2 = { y * cp - z1 * sp } / 1000\n  let z2 = { y * sp + z1 * cp } / 1000\n  Point(x1 + z2 / 2, y2 - z2 / 3)\n}\n\nfn p4(x: Int, y: Int, z: Int, w: Int) -> Point {\n  let yk = view_yaw()\n  let pk = view_pitch()\n  let cy = unit_cos(yk)\n  let sy = unit_sin(yk)\n  let cp = unit_cos(pk)\n  let sp = unit_sin(pk)\n  // Orbit in the x–w and y–w planes so the two 3-cubes separate under drag.\n  let x1 = { x * cy + w * sy } / 1000\n  let w1 = { 0 - x * sy + w * cy } / 1000\n  let y1 = { y * cp - w1 * sp } / 1000\n  let w2 = { y * sp + w1 * cp } / 1000\n  let z1 = z\n  Point(x1 + z1 / 2 + w2 / 2, y1 - z1 / 3 - w2 / 2)\n}\n\nfn seg(a: Point, b: Point, t: Int, thick: Int) -> Path {\n  Path(Line(a, b), t, t + 2, thick)\n}\n\nfn square_frame(s: Int, t: Int) -> List(Path) {\n  let a = Point(0 - s, 0 - s)\n  let b = Point(s, 0 - s)\n  let c = Point(s, s)\n  let d = Point(0 - s, s)\n  [seg(a, b, t, 1), seg(b, c, t, 1), seg(c, d, t, 1), seg(d, a, t, 1)]\n}\n\nfn cube_frame(s: Int, t: Int) -> List(Path) {\n  let p000 = p3(0 - s, 0 - s, 0 - s)\n  let p001 = p3(0 - s, 0 - s, s)\n  let p010 = p3(0 - s, s, 0 - s)\n  let p011 = p3(0 - s, s, s)\n  let p100 = p3(s, 0 - s, 0 - s)\n  let p101 = p3(s, 0 - s, s)\n  let p110 = p3(s, s, 0 - s)\n  let p111 = p3(s, s, s)\n  [\n    seg(p000, p001, t, 1), seg(p000, p010, t, 1), seg(p000, p100, t, 1),\n    seg(p001, p011, t, 1), seg(p001, p101, t, 1),\n    seg(p010, p011, t, 1), seg(p010, p110, t, 1),\n    seg(p100, p101, t, 1), seg(p100, p110, t, 1),\n    seg(p011, p111, t, 1), seg(p101, p111, t, 1), seg(p110, p111, t, 1),\n  ]\n}\n\nfn tesseract_frame(s: Int, t: Int) -> List(Path) {\n  let w0 = 0 - s\n  let w1 = s\n  list.flatten([\n    cube_slice(s, w0, t, 1),\n    cube_slice(s, w1, t, 7),\n    tesseract_joins(s, w0, w1, t),\n    glyph_w_minus(p4(0 - s - 30, 0 - s - 40, 0, w0), 11, t + 2),\n    glyph_w_plus(p4(s + 20, 0 - s - 40, 0, w1), 11, t + 2),\n  ])\n}\n\nfn cube_slice(s: Int, w: Int, t: Int, thick: Int) -> List(Path) {\n  let p000 = p4(0 - s, 0 - s, 0 - s, w)\n  let p001 = p4(0 - s, 0 - s, s, w)\n  let p010 = p4(0 - s, s, 0 - s, w)\n  let p011 = p4(0 - s, s, s, w)\n  let p100 = p4(s, 0 - s, 0 - s, w)\n  let p101 = p4(s, 0 - s, s, w)\n  let p110 = p4(s, s, 0 - s, w)\n  let p111 = p4(s, s, s, w)\n  [\n    seg(p000, p001, t, thick), seg(p000, p010, t, thick), seg(p000, p100, t, thick),\n    seg(p001, p011, t, thick), seg(p001, p101, t, thick),\n    seg(p010, p011, t, thick), seg(p010, p110, t, thick),\n    seg(p100, p101, t, thick), seg(p100, p110, t, thick),\n    seg(p011, p111, t, thick), seg(p101, p111, t, thick), seg(p110, p111, t, thick),\n  ]\n}\n\nfn tesseract_joins(s: Int, w0: Int, w1: Int, t: Int) -> List(Path) {\n  [\n    seg(p4(0 - s, 0 - s, 0 - s, w0), p4(0 - s, 0 - s, 0 - s, w1), t, 5),\n    seg(p4(s, 0 - s, 0 - s, w0), p4(s, 0 - s, 0 - s, w1), t, 5),\n    seg(p4(0 - s, s, 0 - s, w0), p4(0 - s, s, 0 - s, w1), t, 5),\n    seg(p4(s, s, 0 - s, w0), p4(s, s, 0 - s, w1), t, 5),\n    seg(p4(0 - s, 0 - s, s, w0), p4(0 - s, 0 - s, s, w1), t, 5),\n    seg(p4(s, 0 - s, s, w0), p4(s, 0 - s, s, w1), t, 5),\n    seg(p4(0 - s, s, s, w0), p4(0 - s, s, s, w1), t, 5),\n    seg(p4(s, s, s, w0), p4(s, s, s, w1), t, 5),\n  ]\n}\n\nfn glyph_w_minus(p: Point, s: Int, t: Int) -> List(Path) {\n  [\n    seg(Point(p.x, p.y - s), Point(p.x + s, p.y - s), t, 3),\n    seg(Point(p.x, p.y - s), Point(p.x, p.y + s), t, 3),\n    seg(Point(p.x, p.y + s), Point(p.x + s, p.y + s), t, 3),\n    seg(Point(p.x + s + 6, p.y), Point(p.x + s + 18, p.y), t, 3),\n  ]\n}\n\nfn glyph_w_plus(p: Point, s: Int, t: Int) -> List(Path) {\n  [\n    seg(Point(p.x, p.y - s), Point(p.x + s, p.y - s), t, 3),\n    seg(Point(p.x, p.y - s), Point(p.x, p.y + s), t, 3),\n    seg(Point(p.x, p.y + s), Point(p.x + s, p.y + s), t, 3),\n    seg(Point(p.x + s + 6, p.y), Point(p.x + s + 18, p.y), t, 3),\n    seg(Point(p.x + s + 12, p.y - 6), Point(p.x + s + 12, p.y + 6), t, 3),\n  ]\n}\n\nfn sphere3(cx: Int, cy: Int, cz: Int, r: Int, t: Int) -> List(Path) {\n  list.flatten([\n    circ_xy(cx, cy, cz, r, t),\n    circ_xz(cx, cy, cz, r, t),\n    circ_yz(cx, cy, cz, r, t),\n  ])\n}\n\nfn circ_xy(cx: Int, cy: Int, cz: Int, r: Int, t: Int) -> List(Path) {\n  ring3(0, cx, cy, cz, r, 0, 16, t)\n}\n\nfn circ_xz(cx: Int, cy: Int, cz: Int, r: Int, t: Int) -> List(Path) {\n  ring3(1, cx, cy, cz, r, 0, 16, t)\n}\n\nfn circ_yz(cx: Int, cy: Int, cz: Int, r: Int, t: Int) -> List(Path) {\n  ring3(2, cx, cy, cz, r, 0, 16, t)\n}\n\nfn ring3(plane: Int, cx: Int, cy: Int, cz: Int, r: Int, i: Int, n: Int, t: Int) -> List(Path) {\n  case i >= n {\n    True -> []\n    False -> {\n      let a = plane_pt(plane, cx, cy, cz, r, i, n)\n      let b = plane_pt(plane, cx, cy, cz, r, i + 1, n)\n      [seg(a, b, t, 2), ..ring3(plane, cx, cy, cz, r, i + 1, n, t)]\n    }\n  }\n}\n\nfn plane_pt(plane: Int, cx: Int, cy: Int, cz: Int, r: Int, i: Int, n: Int) -> Point {\n  let c = cos_r(r, i, n)\n  let s = sin_r(r, i, n)\n  case plane {\n    0 -> p3(cx + c, cy + s, cz)\n    1 -> p3(cx + c, cy, cz + s)\n    _ -> p3(cx, cy + c, cz + s)\n  }\n}\n\nfn sphere4(cx: Int, cy: Int, cz: Int, cw: Int, r: Int, t: Int) -> List(Path) {\n  list.flatten([\n    circ4_xy(cx, cy, cz, cw, r, t),\n    circ4_xz(cx, cy, cz, cw, r, t),\n    circ4_xw(cx, cy, cz, cw, r, t),\n    circ4_yz(cx, cy, cz, cw, r, t),\n  ])\n}\n\nfn circ4_xy(cx: Int, cy: Int, cz: Int, cw: Int, r: Int, t: Int) -> List(Path) {\n  ring4(0, cx, cy, cz, cw, r, 0, 12, t)\n}\n\nfn circ4_xz(cx: Int, cy: Int, cz: Int, cw: Int, r: Int, t: Int) -> List(Path) {\n  ring4(1, cx, cy, cz, cw, r, 0, 12, t)\n}\n\nfn circ4_xw(cx: Int, cy: Int, cz: Int, cw: Int, r: Int, t: Int) -> List(Path) {\n  ring4(2, cx, cy, cz, cw, r, 0, 12, t)\n}\n\nfn circ4_yz(cx: Int, cy: Int, cz: Int, cw: Int, r: Int, t: Int) -> List(Path) {\n  ring4(3, cx, cy, cz, cw, r, 0, 12, t)\n}\n\nfn ring4(plane: Int, cx: Int, cy: Int, cz: Int, cw: Int, r: Int, i: Int, n: Int, t: Int) -> List(Path) {\n  case i >= n {\n    True -> []\n    False -> {\n      let a = plane4_pt(plane, cx, cy, cz, cw, r, i, n)\n      let b = plane4_pt(plane, cx, cy, cz, cw, r, i + 1, n)\n      [seg(a, b, t, 2), ..ring4(plane, cx, cy, cz, cw, r, i + 1, n, t)]\n    }\n  }\n}\n\nfn plane4_pt(plane: Int, cx: Int, cy: Int, cz: Int, cw: Int, r: Int, i: Int, n: Int) -> Point {\n  let c = cos_r(r, i, n)\n  let s = sin_r(r, i, n)\n  case plane {\n    0 -> p4(cx + c, cy + s, cz, cw)\n    1 -> p4(cx + c, cy, cz + s, cw)\n    2 -> p4(cx + c, cy, cz, cw + s)\n    _ -> p4(cx, cy + c, cz + s, cw)\n  }\n}\n\nfn glyph_m(p: Point, s: Int, t: Int) -> List(Path) {\n  [\n    seg(Point(p.x, p.y + s), Point(p.x, p.y - s), t, 3),\n    seg(Point(p.x, p.y - s), Point(p.x + s / 2, p.y), t, 3),\n    seg(Point(p.x + s / 2, p.y), Point(p.x + s, p.y - s), t, 3),\n    seg(Point(p.x + s, p.y - s), Point(p.x + s, p.y + s), t, 3),\n  ]\n}\n\nfn glyph_u(p: Point, s: Int, t: Int) -> List(Path) {\n  [\n    seg(Point(p.x, p.y - s), Point(p.x, p.y + s / 2), t, 3),\n    seg(Point(p.x, p.y + s / 2), Point(p.x + s / 2, p.y + s), t, 3),\n    seg(Point(p.x + s / 2, p.y + s), Point(p.x + s, p.y + s / 2), t, 3),\n    seg(Point(p.x + s, p.y + s / 2), Point(p.x + s, p.y - s), t, 3),\n  ]\n}\n\nfn glyph_v(p: Point, s: Int, t: Int) -> List(Path) {\n  [\n    seg(Point(p.x, p.y - s), Point(p.x + s / 2, p.y + s), t, 3),\n    seg(Point(p.x + s / 2, p.y + s), Point(p.x + s, p.y - s), t, 3),\n  ]\n}\n\nfn glyph_k(p: Point, s: Int, t: Int) -> List(Path) {\n  [\n    seg(Point(p.x, p.y - s), Point(p.x, p.y + s), t, 3),\n    seg(Point(p.x, p.y), Point(p.x + s, p.y - s), t, 3),\n    seg(Point(p.x, p.y), Point(p.x + s, p.y + s), t, 3),\n  ]\n}\n\nfn glyph_n(p: Point, s: Int, t: Int) -> List(Path) {\n  [\n    seg(Point(p.x, p.y + s), Point(p.x, p.y - s), t, 3),\n    seg(Point(p.x, p.y - s), Point(p.x + s, p.y + s), t, 3),\n    seg(Point(p.x + s, p.y + s), Point(p.x + s, p.y - s), t, 3),\n  ]\n}\n\nfn glyph_x(p: Point, s: Int, t: Int) -> List(Path) {\n  [\n    seg(Point(p.x - s, p.y - s), Point(p.x + s, p.y + s), t, 4),\n    seg(Point(p.x - s, p.y + s), Point(p.x + s, p.y - s), t, 4),\n  ]\n}\n\nfn glyph_e(p: Point, s: Int, t: Int) -> List(Path) {\n  [\n    seg(Point(p.x + s, p.y - s), Point(p.x, p.y - s), t, 3),\n    seg(Point(p.x, p.y - s), Point(p.x, p.y + s), t, 3),\n    seg(Point(p.x, p.y + s), Point(p.x + s, p.y + s), t, 3),\n    seg(Point(p.x, p.y), Point(p.x + s * 2 / 3, p.y), t, 3),\n  ]\n}\n\nfn mark(p: Point, t: Int) -> List(Path) {\n  glyph_x(p, 6, t)\n}\n";

const closure_4d = "fn draw(shape_slider: Int) -> List(Path) {\n  let case_param = 40\n  let closed = shape_slider >= 50\n  let r = 60 + case_param / 2\n  let lx = r * 3 / 4\n  let ly = r / 3\n  let lz = r / 5\n  let lw = r / 6\n  let ix = 0 - r / 4\n  let iy = r / 6\n  let iz = 0 - r / 8\n  let iw = r / 10\n  list.flatten([\n    tesseract_frame(200, 0),\n    glyph_m(Point(-440, -380), 14, 2),\n    set_rim4(closed, r),\n    glyph_u(p4(r + 48, 0 - r - 28, 0, 0), 14, 8),\n    approach_seq4(1, 6, lx / 4, ly / 4, lz / 4, lw / 4, lx, ly, lz, lw, 4, 30),\n    bound_limit4(closed, lx, ly, lz, lw, 55),\n    approach_seq4(1, 6, ix + r / 3, iy - r / 4, iz + r / 5, iw - r / 6, ix, iy, iz, iw, 5, 70),\n    cross4(ix, iy, iz, iw, 9, 90, 5),\n  ])\n}\n\nfn set_rim4(closed: Bool, r: Int) -> List(Path) {\n  case closed {\n    True -> sphere4(0, 0, 0, 0, r, 6)\n    False -> sphere4_thick(0, 0, 0, 0, r, 6, 1)\n  }\n}\n\nfn sphere4_thick(cx: Int, cy: Int, cz: Int, cw: Int, r: Int, t: Int, thick: Int) -> List(Path) {\n  list.flatten([\n    ring4t(0, cx, cy, cz, cw, r, 0, 12, t, thick),\n    ring4t(1, cx, cy, cz, cw, r, 0, 12, t, thick),\n    ring4t(2, cx, cy, cz, cw, r, 0, 12, t, thick),\n  ])\n}\n\nfn ring4t(plane: Int, cx: Int, cy: Int, cz: Int, cw: Int, r: Int, i: Int, n: Int, t: Int, thick: Int) -> List(Path) {\n  case i >= n {\n    True -> []\n    False -> {\n      let a = plane4_pt(plane, cx, cy, cz, cw, r, i, n)\n      let b = plane4_pt(plane, cx, cy, cz, cw, r, i + 1, n)\n      [seg(a, b, t, thick), ..ring4t(plane, cx, cy, cz, cw, r, i + 1, n, t, thick)]\n    }\n  }\n}\n\nfn bound_limit4(closed: Bool, x: Int, y: Int, z: Int, w: Int, t: Int) -> List(Path) {\n  case closed {\n    True -> cross4(x, y, z, w, 10, t, 6)\n    False -> []\n  }\n}\n\nfn cross4(x: Int, y: Int, z: Int, w: Int, s: Int, t: Int, thick: Int) -> List(Path) {\n  let p = p4(x, y, z, w)\n  [\n    seg(Point(p.x - s, p.y - s), Point(p.x + s, p.y + s), t, thick),\n    seg(Point(p.x - s, p.y + s), Point(p.x + s, p.y - s), t, thick),\n  ]\n}\n\nfn approach_seq4(k: Int, n: Int, px: Int, py: Int, pz: Int, pw: Int, lx: Int, ly: Int, lz: Int, lw: Int, thick: Int, t0: Int) -> List(Path) {\n  case k > n {\n    True -> []\n    False -> {\n      let nx = { px + lx } / 2\n      let ny = { py + ly } / 2\n      let nz = { pz + lz } / 2\n      let nw = { pw + lw } / 2\n      list.flatten([\n        cross4(px, py, pz, pw, 6, t0 + k, thick),\n        approach_seq4(k + 1, n, nx, ny, nz, nw, lx, ly, lz, lw, thick, t0),\n      ])\n    }\n  }\n}\n" + geom;

const closure_3d = "fn draw(shape_slider: Int) -> List(Path) {\n  let case_param = 40\n  let closed = shape_slider >= 50\n  let r = 70 + case_param / 2\n  let lx = r * 4 / 5\n  let ly = r * 2 / 5\n  let lz = r / 5\n  let ix = 0 - r / 4\n  let iy = r / 6\n  let iz = 0 - r / 8\n  list.flatten([\n    cube_frame(280, 0),\n    glyph_m(Point(-420, -360), 14, 2),\n    set_rim3(closed, r),\n    glyph_u(p3(r + 50, 0 - r - 30, 0), 14, 8),\n    approach_seq3(1, 7, lx / 4, ly / 4, lz / 4, lx, ly, lz, 4, 30),\n    bound_limit3(closed, lx, ly, lz, 55),\n    approach_seq3(1, 7, ix + r / 3, iy - r / 4, iz + r / 5, ix, iy, iz, 5, 70),\n    cross3(ix, iy, iz, 9, 90, 5),\n  ])\n}\n\nfn set_rim3(closed: Bool, r: Int) -> List(Path) {\n  case closed {\n    True -> sphere3(0, 0, 0, r, 6)\n    False -> sphere_thick(0, 0, 0, r, 6, 1)\n  }\n}\n\nfn sphere_thick(cx: Int, cy: Int, cz: Int, r: Int, t: Int, thick: Int) -> List(Path) {\n  list.flatten([\n    ring3t(0, cx, cy, cz, r, 0, 16, t, thick),\n    ring3t(1, cx, cy, cz, r, 0, 16, t, thick),\n    ring3t(2, cx, cy, cz, r, 0, 16, t, thick),\n  ])\n}\n\nfn ring3t(plane: Int, cx: Int, cy: Int, cz: Int, r: Int, i: Int, n: Int, t: Int, thick: Int) -> List(Path) {\n  case i >= n {\n    True -> []\n    False -> {\n      let a = plane_pt(plane, cx, cy, cz, r, i, n)\n      let b = plane_pt(plane, cx, cy, cz, r, i + 1, n)\n      [seg(a, b, t, thick), ..ring3t(plane, cx, cy, cz, r, i + 1, n, t, thick)]\n    }\n  }\n}\n\nfn bound_limit3(closed: Bool, x: Int, y: Int, z: Int, t: Int) -> List(Path) {\n  case closed {\n    True -> cross3(x, y, z, 10, t, 6)\n    False -> []\n  }\n}\n\nfn cross3(x: Int, y: Int, z: Int, s: Int, t: Int, thick: Int) -> List(Path) {\n  let p = p3(x, y, z)\n  [\n    seg(Point(p.x - s, p.y - s), Point(p.x + s, p.y + s), t, thick),\n    seg(Point(p.x - s, p.y + s), Point(p.x + s, p.y - s), t, thick),\n  ]\n}\n\nfn approach_seq3(k: Int, n: Int, px: Int, py: Int, pz: Int, lx: Int, ly: Int, lz: Int, thick: Int, t0: Int) -> List(Path) {\n  case k > n {\n    True -> []\n    False -> {\n      let nx = { px + lx } / 2\n      let ny = { py + ly } / 2\n      let nz = { pz + lz } / 2\n      list.flatten([\n        cross3(px, py, pz, 6, t0 + k, thick),\n        approach_seq3(k + 1, n, nx, ny, nz, lx, ly, lz, thick, t0),\n      ])\n    }\n  }\n}\n" + geom;

const closure_2d = "fn draw(shape_slider: Int) -> List(Path) {\n  let case_param = 40\n  let closed = shape_slider >= 50\n  let r = 80 + case_param\n  // Boundary limit L on ∂; interior limit I well inside.\n  let lx = r * 4 / 5\n  let ly = r * 3 / 5\n  let ix = 0 - r / 4\n  let iy = r / 5\n  list.flatten([\n    square_frame(420, 0),\n    glyph_m(Point(-470, -470), 14, 2),\n    set_rim(closed, r),\n    glyph_u(Point(r + 48, 0 - r - 40), 14, 10),\n    // yₙ → L (boundary); L drawn only when closed.\n    approach_seq(1, 8, lx / 4, ly / 4, lx, ly, 4, 30),\n    bound_limit(closed, Point(lx, ly), 55),\n    // xₙ → I (interior); I always in the set.\n    approach_seq(1, 8, ix + r / 2, iy - r / 3, ix, iy, 5, 70),\n    cross(Point(ix, iy), 9, 90, 5),\n  ])\n}\n\nfn set_rim(closed: Bool, r: Int) -> List(Path) {\n  case closed {\n    True -> circle(Point(0, 0), r, 6, 2)\n    False -> circle(Point(0, 0), r, 6, 1)\n  }\n}\n\nfn bound_limit(closed: Bool, p: Point, t: Int) -> List(Path) {\n  case closed {\n    True -> cross(p, 10, t, 6)\n    False -> []\n  }\n}\n\nfn cross(p: Point, s: Int, t: Int, thick: Int) -> List(Path) {\n  [\n    seg(Point(p.x - s, p.y - s), Point(p.x + s, p.y + s), t, thick),\n    seg(Point(p.x - s, p.y + s), Point(p.x + s, p.y - s), t, thick),\n  ]\n}\n\nfn approach_seq(k: Int, n: Int, px: Int, py: Int, lx: Int, ly: Int, thick: Int, t0: Int) -> List(Path) {\n  case k > n {\n    True -> []\n    False -> {\n      let nx = { px + lx } / 2\n      let ny = { py + ly } / 2\n      list.flatten([\n        cross(Point(px, py), 6, t0 + k, thick),\n        approach_seq(k + 1, n, nx, ny, lx, ly, thick, t0),\n      ])\n    }\n  }\n}\n" + geom;

const cont_4d = "fn draw(shape_slider: Int) -> List(Path) {\n  let case_param = 40\n  let eps = 22 + shape_slider / 3\n  let a = case_param - 50\n  // 3D spaces: M and N as separate cubes with δ / ε balls.\n  let ms = 110\n  let ns = 110\n  let mox = 0 - 200\n  let nox = 200\n  let ax = mox + a / 2\n  let ay = a / 4\n  let az = 0 - a / 5\n  let fx = nox + a / 3\n  let fy = 0 - a / 4\n  let fz = a / 6\n  let delta = case eps * 2 / 3 < 18 {\n    True -> 18\n    False -> case eps * 2 / 3 > 55 {\n      True -> 55\n      False -> eps * 2 / 3\n    }\n  }\n  list.flatten([\n    cube_at(mox, 0, 0, ms, 1),\n    glyph_m(Point(-420, 300), 14, 4),\n    cube_at(nox, 0, 0, ns, 7),\n    glyph_n(Point(360, -340), 14, 8),\n    // δ-ball with colored diameters (orange)\n    nbhd_3d(ax, ay, az, delta, 20, 2),\n    glyph_x(p3(ax, ay, az), 7, 22),\n    glyph_delta(p3(ax + delta + 18, ay - delta, az), 10, 24),\n    // ε-ball with colored diameters (green)\n    nbhd_3d(fx, fy, fz, eps, 30, 5),\n    mark(p3(fx, fy, fz), 32),\n    glyph_e(p3(fx + eps + 18, fy - eps, fz), 10, 34),\n    [seg(p3(ax, ay, az), p3(fx, fy, fz), 40, 4)],\n  ])\n}\n\nfn cube_at(cx: Int, cy: Int, cz: Int, s: Int, thick: Int) -> List(Path) {\n  let p000 = p3(cx - s, cy - s, cz - s)\n  let p001 = p3(cx - s, cy - s, cz + s)\n  let p010 = p3(cx - s, cy + s, cz - s)\n  let p011 = p3(cx - s, cy + s, cz + s)\n  let p100 = p3(cx + s, cy - s, cz - s)\n  let p101 = p3(cx + s, cy - s, cz + s)\n  let p110 = p3(cx + s, cy + s, cz - s)\n  let p111 = p3(cx + s, cy + s, cz + s)\n  [\n    seg(p000, p001, 2, thick), seg(p000, p010, 2, thick), seg(p000, p100, 2, thick),\n    seg(p001, p011, 2, thick), seg(p001, p101, 2, thick),\n    seg(p010, p011, 2, thick), seg(p010, p110, 2, thick),\n    seg(p100, p101, 2, thick), seg(p100, p110, 2, thick),\n    seg(p011, p111, 2, thick), seg(p101, p111, 2, thick), seg(p110, p111, 2, thick),\n  ]\n}\n\nfn nbhd_3d(cx: Int, cy: Int, cz: Int, r: Int, t: Int, thick: Int) -> List(Path) {\n  list.flatten([\n    sphere_thick(cx, cy, cz, r, t, thick),\n    [\n      seg(p3(cx - r, cy, cz), p3(cx + r, cy, cz), t, thick),\n      seg(p3(cx, cy - r, cz), p3(cx, cy + r, cz), t, thick),\n      seg(p3(cx, cy, cz - r), p3(cx, cy, cz + r), t, thick),\n    ],\n  ])\n}\n\nfn sphere_thick(cx: Int, cy: Int, cz: Int, r: Int, t: Int, thick: Int) -> List(Path) {\n  list.flatten([\n    ring3t(0, cx, cy, cz, r, 0, 16, t, thick),\n    ring3t(1, cx, cy, cz, r, 0, 16, t, thick),\n    ring3t(2, cx, cy, cz, r, 0, 16, t, thick),\n  ])\n}\n\nfn ring3t(plane: Int, cx: Int, cy: Int, cz: Int, r: Int, i: Int, n: Int, t: Int, thick: Int) -> List(Path) {\n  case i >= n {\n    True -> []\n    False -> {\n      let a = plane_pt(plane, cx, cy, cz, r, i, n)\n      let b = plane_pt(plane, cx, cy, cz, r, i + 1, n)\n      [seg(a, b, t, thick), ..ring3t(plane, cx, cy, cz, r, i + 1, n, t, thick)]\n    }\n  }\n}\n\nfn glyph_delta(p: Point, s: Int, t: Int) -> List(Path) {\n  [\n    seg(Point(p.x, p.y - s), Point(p.x, p.y + s), t, 3),\n    seg(Point(p.x, p.y - s), Point(p.x + s, p.y - s / 2), t, 3),\n    seg(Point(p.x + s, p.y - s / 2), Point(p.x, p.y), t, 3),\n  ]\n}\n" + geom;

const cont_3d = "fn draw(shape_slider: Int) -> List(Path) {\n  let case_param = 40\n  let eps = 24 + shape_slider / 2\n  let a = case_param - 50\n  // 2D spaces: M left, N right — separate square frames.\n  let mh = 160\n  let nh = 160\n  let mcx = 0 - 220\n  let mcy = 20\n  let ncx = 220\n  let ncy = 20\n  let ax = mcx + a\n  let ay = mcy + a / 3\n  let fx = ncx + a / 2\n  let fy = ncy + a / 4\n  let delta = case eps * 2 / 3 < 20 {\n    True -> 20\n    False -> case eps * 2 / 3 > 70 {\n      True -> 70\n      False -> eps * 2 / 3\n    }\n  }\n  list.flatten([\n    square_at(mcx, mcy, mh, 1),\n    glyph_m(Point(mcx - mh - 40, mcy + mh + 20), 14, 4),\n    square_at(ncx, ncy, nh, 7),\n    glyph_n(Point(ncx + nh + 16, ncy + nh + 20), 14, 8),\n    // δ-ball orange + axis ticks\n    nbhd_2d(Point(ax, ay), delta, 20, 2),\n    glyph_x(Point(ax, ay), 7, 22),\n    glyph_delta(Point(ax + delta + 16, ay - delta - 8), 10, 24),\n    // ε-ball green + axis ticks\n    nbhd_2d(Point(fx, fy), eps, 30, 5),\n    mark(Point(fx, fy), 32),\n    glyph_e(Point(fx + eps + 16, fy - eps - 8), 10, 34),\n    [seg(Point(ax, ay), Point(fx, fy), 40, 4)],\n  ])\n}\n\nfn square_at(cx: Int, cy: Int, h: Int, thick: Int) -> List(Path) {\n  [\n    seg(Point(cx - h, cy - h), Point(cx + h, cy - h), 2, thick),\n    seg(Point(cx + h, cy - h), Point(cx + h, cy + h), 2, thick),\n    seg(Point(cx + h, cy + h), Point(cx - h, cy + h), 2, thick),\n    seg(Point(cx - h, cy + h), Point(cx - h, cy - h), 2, thick),\n  ]\n}\n\nfn nbhd_2d(c: Point, r: Int, t: Int, thick: Int) -> List(Path) {\n  let tick = 14\n  list.flatten([\n    circle(c, r, t, thick),\n    [\n      seg(Point(c.x - r, c.y - tick), Point(c.x - r, c.y + tick), t, thick),\n      seg(Point(c.x + r, c.y - tick), Point(c.x + r, c.y + tick), t, thick),\n      seg(Point(c.x - tick, c.y - r), Point(c.x + tick, c.y - r), t, thick),\n      seg(Point(c.x - tick, c.y + r), Point(c.x + tick, c.y + r), t, thick),\n    ],\n  ])\n}\n\nfn glyph_delta(p: Point, s: Int, t: Int) -> List(Path) {\n  [\n    seg(Point(p.x, p.y - s), Point(p.x, p.y + s), t, 3),\n    seg(Point(p.x, p.y - s), Point(p.x + s, p.y - s / 2), t, 3),\n    seg(Point(p.x + s, p.y - s / 2), Point(p.x, p.y), t, 3),\n  ]\n}\n" + geom;

const cont_2d = "fn draw(shape_slider: Int) -> List(Path) {\n  let case_param = 40\n  let eps = 20 + shape_slider / 2\n  let a = case_param - 50\n  // 1D spaces: M on top, N below. f stretches a little so δ < ε locally.\n  let mx0 = 0 - 280\n  let mx1 = 280\n  let my = 140\n  let nx0 = 0 - 280\n  let nx1 = 280\n  let ny = 0 - 160\n  let ax = a * 2\n  let fa = a\n  let delta = case eps / 2 < 16 {\n    True -> 16\n    False -> case eps / 2 > 70 {\n      True -> 70\n      False -> eps / 2\n    }\n  }\n  list.flatten([\n    line_space(mx0, mx1, my, 1),\n    glyph_m(Point(mx0 - 40, my + 36), 14, 4),\n    line_space(nx0, nx1, ny, 7),\n    glyph_n(Point(nx0 - 40, ny - 40), 14, 8),\n    // δ-nbhd in M (orange) with vertical end markers\n    nbhd_1d(ax, my, delta, 20, 2),\n    glyph_x(Point(ax, my), 7, 22),\n    glyph_delta(Point(ax + delta + 18, my + 32), 10, 24),\n    // ε-nbhd in N (green) with vertical end markers\n    nbhd_1d(fa, ny, eps, 30, 5),\n    mark(Point(fa, ny), 32),\n    glyph_e(Point(fa + eps + 18, ny - 36), 10, 34),\n    // f: M → N\n    [seg(Point(ax, my - 14), Point(fa, ny + 14), 40, 4)],\n  ])\n}\n\nfn line_space(x0: Int, x1: Int, y: Int, thick: Int) -> List(Path) {\n  [\n    seg(Point(x0, y), Point(x1, y), 2, thick),\n    seg(Point(x0, y - 10), Point(x0, y + 10), 2, thick),\n    seg(Point(x1, y - 10), Point(x1, y + 10), 2, thick),\n  ]\n}\n\nfn nbhd_1d(c: Int, y: Int, r: Int, t: Int, thick: Int) -> List(Path) {\n  let h = 22\n  [\n    seg(Point(c - r, y), Point(c + r, y), t, thick),\n    seg(Point(c - r, y - h), Point(c - r, y + h), t, thick),\n    seg(Point(c + r, y - h), Point(c + r, y + h), t, thick),\n    seg(Point(c - r, y - h), Point(c + r, y - h), t, thick),\n  ]\n}\n\nfn glyph_delta(p: Point, s: Int, t: Int) -> List(Path) {\n  [\n    seg(Point(p.x, p.y - s), Point(p.x, p.y + s), t, 3),\n    seg(Point(p.x, p.y - s), Point(p.x + s, p.y - s / 2), t, 3),\n    seg(Point(p.x + s, p.y - s / 2), Point(p.x, p.y), t, 3),\n  ]\n}\n" + geom;

const limit_4d = "fn draw(shape_slider: Int) -> List(Path) {\n  let case_param = 40\n  // Keep nests light: full sphere4 × many terms blows the eval step budget\n  // at some orbit angles.\n  let n = 4\n  let half = 200\n  let r_max = half - 12\n  let cx = 0\n  let cy = 0\n  let cz = 0\n  let cw = 0\n  // Off-axis start so the sequence changes x, y, z, and w while halving toward x.\n  let sx = r_max * 2 / 5\n  let sy = r_max / 6\n  let sz = r_max / 5\n  let sw = r_max / 4\n  list.flatten([\n    tesseract_frame(half, 0),\n    glyph_m(Point(-440, -380), 14, 2),\n    glyph_x(p4(cx, cy, cz, cw), 8, 10),\n    seq_halve4(1, n, sx, sy, sz, sw, cx, cy, cz, cw, r_max, 14),\n    infinity_tail_4d(n, sx, sy, sz, sw, cx, cy, cz, cw),\n  ])\n}\n\nfn abs_i(n: Int) -> Int {\n  case n < 0 {\n    True -> 0 - n\n    False -> n\n  }\n}\n\nfn max2(a: Int, b: Int) -> Int {\n  case a > b {\n    True -> a\n    False -> b\n  }\n}\n\nfn min2(a: Int, b: Int) -> Int {\n  case a < b {\n    True -> a\n    False -> b\n  }\n}\n\nfn hyp2(a: Int, b: Int) -> Int {\n  let aa = abs_i(a)\n  let bb = abs_i(b)\n  max2(aa, bb) + min2(aa, bb) * 3 / 4\n}\n\nfn dist4(px: Int, py: Int, pz: Int, pw: Int, cx: Int, cy: Int, cz: Int, cw: Int) -> Int {\n  hyp2(hyp2(hyp2(px - cx, py - cy), pz - cz), pw - cw)\n}\n\n/// Lighter 4-sphere for nests: 3 planes × 8 chords (still reads as 4D when orbiting).\nfn nest_sphere4(cx: Int, cy: Int, cz: Int, cw: Int, r: Int, t: Int) -> List(Path) {\n  list.flatten([\n    nest_ring4(0, cx, cy, cz, cw, r, 0, 8, t),\n    nest_ring4(2, cx, cy, cz, cw, r, 0, 8, t),\n    nest_ring4(3, cx, cy, cz, cw, r, 0, 8, t),\n  ])\n}\n\nfn nest_ring4(plane: Int, cx: Int, cy: Int, cz: Int, cw: Int, r: Int, i: Int, n: Int, t: Int) -> List(Path) {\n  case i >= n {\n    True -> []\n    False -> {\n      let a = nest_plane4(plane, cx, cy, cz, cw, r, i, n)\n      let b = nest_plane4(plane, cx, cy, cz, cw, r, i + 1, n)\n      [seg(a, b, t, 2), ..nest_ring4(plane, cx, cy, cz, cw, r, i + 1, n, t)]\n    }\n  }\n}\n\nfn nest_plane4(plane: Int, cx: Int, cy: Int, cz: Int, cw: Int, r: Int, i: Int, n: Int) -> Point {\n  let c = cos_r(r, i, n)\n  let s = sin_r(r, i, n)\n  case plane {\n    0 -> p4(cx + c, cy + s, cz, cw)\n    2 -> p4(cx + c, cy, cz, cw + s)\n    _ -> p4(cx, cy + c, cz + s, cw)\n  }\n}\n\nfn seq_halve4(k: Int, n: Int, px: Int, py: Int, pz: Int, pw: Int, cx: Int, cy: Int, cz: Int, cw: Int, outer_d: Int, t0: Int) -> List(Path) {\n  case k > n {\n    True -> []\n    False -> {\n      let nx = { px + cx } / 2\n      let ny = { py + cy } / 2\n      let nz = { pz + cz } / 2\n      let nw = { pw + cw } / 2\n      let d = dist4(px, py, pz, pw, cx, cy, cz, cw)\n      let r = { d + outer_d } / 2\n      list.flatten([\n        nest_sphere4(cx, cy, cz, cw, r, t0 + k * 2),\n        mark(p4(px, py, pz, pw), t0 + k * 2 + 1),\n        seq_halve4(k + 1, n, nx, ny, nz, nw, cx, cy, cz, cw, d, t0),\n      ])\n    }\n  }\n}\n\nfn term_coord4(k: Int, s: Int, c: Int) -> Int {\n  case k <= 1 {\n    True -> s\n    False -> { term_coord4(k - 1, s, c) + c } / 2\n  }\n}\n\nfn term_at4(k: Int, sx: Int, sy: Int, sz: Int, sw: Int, cx: Int, cy: Int, cz: Int, cw: Int) -> Point {\n  p4(\n    term_coord4(k, sx, cx),\n    term_coord4(k, sy, cy),\n    term_coord4(k, sz, cz),\n    term_coord4(k, sw, cw),\n  )\n}\n\nfn infinity_tail_4d(n: Int, sx: Int, sy: Int, sz: Int, sw: Int, cx: Int, cy: Int, cz: Int, cw: Int) -> List(Path) {\n  let a = term_at4(n + 1, sx, sy, sz, sw, cx, cy, cz, cw)\n  let b = term_at4(n + 2, sx, sy, sz, sw, cx, cy, cz, cw)\n  list.flatten([\n    ghost_mark4(a, 55),\n    ghost_mark4(b, 57),\n  ])\n}\n\nfn ghost_mark4(p: Point, t: Int) -> List(Path) {\n  glyph_x(p, 3, t)\n}\n" + geom;

const limit_3d = "fn draw(shape_slider: Int) -> List(Path) {\n  let case_param = 40\n  let n = 6\n  let half = 280\n  let r_max = half - 12\n  let cx = 0\n  let cy = 0\n  let cz = 0\n  // Off-axis start so the sequence changes x, y, and z while halving toward x.\n  // Distances kept under r_max so every nest stays inside M.\n  let sx = r_max * 2 / 5\n  let sy = r_max / 6\n  let sz = r_max / 4\n  list.flatten([\n    cube_frame(half, 0),\n    glyph_m(Point(-420, -360), 14, 2),\n    glyph_x(p3(cx, cy, cz), 8, 10),\n    seq_halve3(1, n, sx, sy, sz, cx, cy, cz, r_max, 14),\n    infinity_tail_3d(n, sx, sy, sz, cx, cy, cz),\n  ])\n}\n\nfn abs_i(n: Int) -> Int {\n  case n < 0 {\n    True -> 0 - n\n    False -> n\n  }\n}\n\nfn max2(a: Int, b: Int) -> Int {\n  case a > b {\n    True -> a\n    False -> b\n  }\n}\n\nfn min2(a: Int, b: Int) -> Int {\n  case a < b {\n    True -> a\n    False -> b\n  }\n}\n\nfn hyp2(a: Int, b: Int) -> Int {\n  let aa = abs_i(a)\n  let bb = abs_i(b)\n  max2(aa, bb) + min2(aa, bb) * 3 / 4\n}\n\nfn dist3(px: Int, py: Int, pz: Int, cx: Int, cy: Int, cz: Int) -> Int {\n  hyp2(hyp2(px - cx, py - cy), pz - cz)\n}\n\nfn seq_halve3(k: Int, n: Int, px: Int, py: Int, pz: Int, cx: Int, cy: Int, cz: Int, outer_d: Int, t0: Int) -> List(Path) {\n  case k > n {\n    True -> []\n    False -> {\n      let nx = { px + cx } / 2\n      let ny = { py + cy } / 2\n      let nz = { pz + cz } / 2\n      let d = dist3(px, py, pz, cx, cy, cz)\n      let r = { d + outer_d } / 2\n      list.flatten([\n        sphere3(cx, cy, cz, r, t0 + k * 2),\n        mark(p3(px, py, pz), t0 + k * 2 + 1),\n        seq_halve3(k + 1, n, nx, ny, nz, cx, cy, cz, d, t0),\n      ])\n    }\n  }\n}\n\nfn term_coord3(k: Int, s: Int, c: Int) -> Int {\n  case k <= 1 {\n    True -> s\n    False -> { term_coord3(k - 1, s, c) + c } / 2\n  }\n}\n\nfn term_at3(k: Int, sx: Int, sy: Int, sz: Int, cx: Int, cy: Int, cz: Int) -> Point {\n  p3(term_coord3(k, sx, cx), term_coord3(k, sy, cy), term_coord3(k, sz, cz))\n}\n\nfn infinity_tail_3d(n: Int, sx: Int, sy: Int, sz: Int, cx: Int, cy: Int, cz: Int) -> List(Path) {\n  let a = term_at3(n + 1, sx, sy, sz, cx, cy, cz)\n  let b = term_at3(n + 2, sx, sy, sz, cx, cy, cz)\n  let c = term_at3(n + 3, sx, sy, sz, cx, cy, cz)\n  list.flatten([\n    ghost_mark3(a, 55),\n    ghost_mark3(b, 57),\n    ghost_mark3(c, 59),\n  ])\n}\n\nfn ghost_mark3(p: Point, t: Int) -> List(Path) {\n  glyph_x(p, 3, t)\n}\n" + geom;

const limit_2d = "fn draw(shape_slider: Int) -> List(Path) {\n  let case_param = 40\n  let n = 12\n  let half = 420\n  // Largest nest strictly inside M; x₁ inside that ball (not on ∂).\n  // Each next ball radius sits between d(x_k) and d(x_{k−1}) so x_k ∈ U_k\n  // and the previous term is left outside.\n  let r_max = half - 12\n  let cx = 0\n  let cy = 0\n  // Off-axis start so the sequence changes both x and y while halving toward x.\n  let sx = r_max * 2 / 3\n  let sy = r_max / 3\n  list.flatten([\n    square_frame(half, 0),\n    glyph_m(Point(0 - half - 50, 0 - half - 50), 14, 2),\n    glyph_x(Point(cx, cy), 8, 10),\n    seq_halve(1, n, sx, sy, cx, cy, r_max, 14),\n    infinity_tail_2d(n, sx, sy, cx, cy),\n  ])\n}\n\nfn nest_ball(c: Point, r: Int, t0: Int) -> List(Path) {\n  // Same 32-segment circle helper as Euclidean r-neighborhoods.\n  circle(c, r, t0, 2)\n}\n\nfn abs_i(n: Int) -> Int {\n  case n < 0 {\n    True -> 0 - n\n    False -> n\n  }\n}\n\nfn max2(a: Int, b: Int) -> Int {\n  case a > b {\n    True -> a\n    False -> b\n  }\n}\n\nfn min2(a: Int, b: Int) -> Int {\n  case a < b {\n    True -> a\n    False -> b\n  }\n}\n\nfn dist2(px: Int, py: Int, cx: Int, cy: Int) -> Int {\n  let dx = abs_i(px - cx)\n  let dy = abs_i(py - cy)\n  max2(dx, dy) + min2(dx, dy) * 3 / 4\n}\n\nfn seq_halve(k: Int, n: Int, px: Int, py: Int, cx: Int, cy: Int, outer_d: Int, t0: Int) -> List(Path) {\n  case k > n {\n    True -> []\n    False -> {\n      let nx = { px + cx } / 2\n      let ny = { py + cy } / 2\n      let d = dist2(px, py, cx, cy)\n      // Strictly between d and outer_d ⇒ point inside, previous term outside.\n      let r = { d + outer_d } / 2\n      list.flatten([\n        nest_ball(Point(cx, cy), r, t0 + k * 2),\n        mark(Point(px, py), t0 + k * 2 + 1),\n        seq_halve(k + 1, n, nx, ny, cx, cy, d, t0),\n      ])\n    }\n  }\n}\n\nfn term_at(k: Int, sx: Int, sy: Int, cx: Int, cy: Int) -> Point {\n  case k <= 1 {\n    True -> Point(sx, sy)\n    False -> {\n      let p = term_at(k - 1, sx, sy, cx, cy)\n      Point({ p.x + cx } / 2, { p.y + cy } / 2)\n    }\n  }\n}\n\nfn infinity_tail_2d(n: Int, sx: Int, sy: Int, cx: Int, cy: Int) -> List(Path) {\n  let a = term_at(n + 1, sx, sy, cx, cy)\n  let b = term_at(n + 2, sx, sy, cx, cy)\n  let c = term_at(n + 3, sx, sy, cx, cy)\n  list.flatten([\n    ghost_mark(a, 55),\n    ghost_mark(b, 57),\n    ghost_mark(c, 59),\n  ])\n}\n\nfn ghost_mark(p: Point, t: Int) -> List(Path) {\n  glyph_x(p, 3, t)\n}\n" + geom;

const conn_4d = "fn draw(shape_slider: Int) -> List(Path) {\n  let case_param = 40\n  let joined = shape_slider >= 50\n  let rad = 40 + case_param / 4\n  // Apart: opposite w-slices. Joined: same w-slice and overlapping in xyz.\n  let wn = case joined {\n    True -> 0\n    False -> 0 - 180\n  }\n  let wp = case joined {\n    True -> 0\n    False -> 180\n  }\n  let sep = case joined {\n    True -> rad\n    False -> 80\n  }\n  let lx = 0 - sep / 2\n  let rx = sep / 2\n  list.flatten([\n    tesseract_frame(200, 0),\n    glyph_m(Point(-440, -380), 14, 2),\n    sphere4(lx, 0, 0, wn, rad, 6),\n    glyph_u(p4(lx - 18, 0 - rad - 50, 0, wn), 14, 10),\n    sphere4(rx, 0, 0, wp, rad, 12),\n    glyph_v(p4(rx + 10, 0 - rad - 50, 0, wp), 14, 16),\n  ])\n}\n" + geom;

const conn_3d = "fn draw(shape_slider: Int) -> List(Path) {\n  let case_param = 40\n  let joined = shape_slider >= 50\n  let rad = 48 + case_param / 3\n  let sep = case joined {\n    True -> rad\n    False -> 220\n  }\n  let lx = 0 - sep / 2\n  let rx = sep / 2\n  list.flatten([\n    cube_frame(280, 0),\n    glyph_m(Point(-420, -360), 14, 2),\n    sphere3(lx, 0, 0, rad, 6),\n    glyph_u(p3(lx - 20, 0 - rad - 50, 0), 14, 10),\n    sphere3(rx, 0, 0, rad, 12),\n    glyph_v(p3(rx + 10, 0 - rad - 50, 0), 14, 16),\n  ])\n}\n" + geom;

const conn_2d = "fn draw(shape_slider: Int) -> List(Path) {\n  let case_param = 40\n  let joined = shape_slider >= 50\n  let rad = 55 + case_param / 2\n  // Apart: U ∩ V = ∅. Joined: centers closer than 2·rad so the open disks meet.\n  let sep = case joined {\n    True -> rad\n    False -> 280\n  }\n  let lx = 0 - sep / 2\n  let rx = sep / 2\n  list.flatten([\n    square_frame(420, 0),\n    glyph_m(Point(-470, -470), 14, 2),\n    circle(Point(lx, 0), rad, 6, 2),\n    glyph_u(Point(lx - 28, 0 - rad - 55), 14, 10),\n    circle(Point(rx, 0), rad, 12, 2),\n    glyph_v(Point(rx + 10, 0 - rad - 55), 14, 16),\n  ])\n}\n" + geom;

const cover_4d = "fn draw(shape_slider: Int) -> List(Path) {\n  let case_param = 40\n  let half = 200\n  let k_dim = case_param\n  let max_sets = 4\n  let sets = 1 + shape_slider * { max_sets - 1 } / 100\n  let span = half * 2 / 5\n  list.flatten([\n    tesseract_frame(half, 0),\n    glyph_m(Point(-440, -380), 14, 2),\n    draw_k4(k_dim, span, 2),\n    glyph_k(Point(-440, 280), 14, 6),\n    glyph_u(Point(-440, 320), 12, 8),\n    cover4(0, sets, k_dim, span, half),\n  ])\n}\n\nfn draw_k4(k_dim: Int, span: Int, t: Int) -> List(Path) {\n  case k_dim {\n    0 -> [\n      seg(p4(0 - 6, 0 - 6, 0, 0), p4(6, 6, 0, 0), t, 6),\n      seg(p4(0 - 6, 6, 0, 0), p4(6, 0 - 6, 0, 0), t, 6),\n    ]\n    1 -> [seg(p4(0 - span, 0, 0, 0), p4(span, 0, 0, 0), t, 6)]\n    2 -> [\n      seg(p4(0 - span, 0 - span, 0, 0), p4(span, 0 - span, 0, 0), t, 6),\n      seg(p4(span, 0 - span, 0, 0), p4(span, span, 0, 0), t, 6),\n      seg(p4(span, span, 0, 0), p4(0 - span, span, 0, 0), t, 6),\n      seg(p4(0 - span, span, 0, 0), p4(0 - span, 0 - span, 0, 0), t, 6),\n    ]\n    3 -> k_ball4(0, 0, 0, 0, span, t)\n    _ -> k_ball4(0, 0, 0, 0, span, t)\n  }\n}\n\nfn k_ball4(cx: Int, cy: Int, cz: Int, cw: Int, r: Int, t: Int) -> List(Path) {\n  list.flatten([\n    k_ring4(0, cx, cy, cz, cw, r, 0, 8, t),\n    k_ring4(2, cx, cy, cz, cw, r, 0, 8, t),\n  ])\n}\n\nfn k_ring4(plane: Int, cx: Int, cy: Int, cz: Int, cw: Int, r: Int, i: Int, n: Int, t: Int) -> List(Path) {\n  case i >= n {\n    True -> []\n    False -> {\n      let a = plane4_pt(plane, cx, cy, cz, cw, r, i, n)\n      let b = plane4_pt(plane, cx, cy, cz, cw, r, i + 1, n)\n      [seg(a, b, t, 6), ..k_ring4(plane, cx, cy, cz, cw, r, i + 1, n, t)]\n    }\n  }\n}\n\nfn light_ball4(cx: Int, cy: Int, cz: Int, cw: Int, r: Int, t: Int) -> List(Path) {\n  list.flatten([\n    ring4(0, cx, cy, cz, cw, r, 0, 8, t),\n    ring4(2, cx, cy, cz, cw, r, 0, 8, t),\n  ])\n}\n\nfn abs_i(n: Int) -> Int {\n  case n < 0 {\n    True -> 0 - n\n    False -> n\n  }\n}\n\nfn max2(a: Int, b: Int) -> Int {\n  case a > b {\n    True -> a\n    False -> b\n  }\n}\n\nfn min2(a: Int, b: Int) -> Int {\n  case a < b {\n    True -> a\n    False -> b\n  }\n}\n\nfn hyp(a: Int, b: Int) -> Int {\n  let aa = abs_i(a)\n  let bb = abs_i(b)\n  max2(aa, bb) + min2(aa, bb) * 3 / 4\n}\n\nfn cover_rho4(sets: Int, span: Int, k_dim: Int) -> Int {\n  case k_dim {\n    2 ->\n      case sets {\n        1 -> 0\n        2 -> span / 5\n        3 -> span / 5\n        4 -> span / 5\n        _ -> span / 2\n      }\n    _ ->\n      case sets {\n        1 -> 0\n        2 -> span * 2 / 5\n        _ -> span / 2\n      }\n  }\n}\n\nfn cover4_cx(i: Int, sets: Int, k_dim: Int, span: Int) -> Int {\n  case k_dim {\n    0 -> {\n      let ring = 22 + sets * 2\n      let ang = case sets {\n        1 -> 0\n        _ -> i * 32 / sets\n      }\n      ring * unit_cos(ang) / 1000\n    }\n    1 -> {\n      let step = 2 * span / sets\n      0 - span + i * step + step / 2\n    }\n    _ -> {\n      let rho = cover_rho4(sets, span, k_dim)\n      let ang = case sets {\n        1 -> 0\n        _ -> i * 32 / sets\n      }\n      rho * unit_cos(ang) / 1000\n    }\n  }\n}\n\nfn cover4_cy(i: Int, sets: Int, k_dim: Int, span: Int) -> Int {\n  case k_dim {\n    0 -> {\n      let ring = 22 + sets * 2\n      let ang = case sets {\n        1 -> 0\n        _ -> i * 32 / sets\n      }\n      ring * unit_sin(ang) / 1000\n    }\n    1 -> 0\n    _ -> {\n      let rho = cover_rho4(sets, span, k_dim)\n      let ang = case sets {\n        1 -> 0\n        _ -> i * 32 / sets\n      }\n      rho * unit_sin(ang) / 1000\n    }\n  }\n}\n\nfn cover4_cz(i: Int, sets: Int, k_dim: Int, span: Int) -> Int {\n  case k_dim < 3 {\n    True -> 0\n    False -> {\n      let rho = cover_rho4(sets, span, k_dim)\n      case sets {\n        1 -> 0\n        _ -> rho * unit_cos(i * 32 / sets + 8) / 2000\n      }\n    }\n  }\n}\n\nfn cover4_cw(i: Int, sets: Int, k_dim: Int, span: Int) -> Int {\n  case k_dim < 3 {\n    True -> 0\n    False -> {\n      let rho = cover_rho4(sets, span, k_dim)\n      case sets {\n        1 -> 0\n        _ -> rho * unit_sin(i * 32 / sets + 8) / 2000\n      }\n    }\n  }\n}\n\nfn cover4_radius(sets: Int, k_dim: Int, span: Int, half: Int, cx: Int, cy: Int, cz: Int, cw: Int) -> Int {\n  let r_want = case k_dim {\n    0 -> {\n      let ring = 22 + sets * 2\n      ring + 30\n    }\n    1 -> span / sets + 28\n    2 -> {\n      let rho = cover_rho4(sets, span, k_dim)\n      case sets {\n        1 -> hyp(span, span) + 4\n        _ -> hyp(span, span) - rho / 2 + 12\n      }\n    }\n    _ -> {\n      let rho = cover_rho4(sets, span, k_dim)\n      case sets {\n        1 -> span + 12\n        _ -> span + rho / 2 + 28\n      }\n    }\n  }\n  let reach = max2(max2(abs_i(cx), abs_i(cy)), max2(abs_i(cz), abs_i(cw)))\n  let r_max = half - reach - 4\n  case r_want > r_max {\n    True -> r_max\n    False -> r_want\n  }\n}\n\nfn cover4(i: Int, sets: Int, k_dim: Int, span: Int, half: Int) -> List(Path) {\n  case i >= sets {\n    True -> []\n    False -> {\n      let cx = cover4_cx(i, sets, k_dim, span)\n      let cy = cover4_cy(i, sets, k_dim, span)\n      let cz = cover4_cz(i, sets, k_dim, span)\n      let cw = cover4_cw(i, sets, k_dim, span)\n      let r = cover4_radius(sets, k_dim, span, half, cx, cy, cz, cw)\n      list.append(\n        light_ball4(cx, cy, cz, cw, r, i * 3 + 8),\n        cover4(i + 1, sets, k_dim, span, half),\n      )\n    }\n  }\n}\n" + geom;

const cover_3d = "fn draw(shape_slider: Int) -> List(Path) {\n  let case_param = 40\n  let half = 260\n  let k_dim = case_param\n  // Cap at 4 cover balls — denser grids hit the eval step limit in 3D.\n  let max_sets = 4\n  let sets = 1 + shape_slider * { max_sets - 1 } / 100\n  let span = half * 2 / 5\n  list.flatten([\n    cube_frame(half, 0),\n    glyph_m(Point(-420, -360), 14, 2),\n    draw_k3(k_dim, span, 2),\n    glyph_k(Point(-420, 260), 14, 6),\n    glyph_u(Point(-420, 300), 12, 8),\n    cover3(0, sets, k_dim, span, half),\n  ])\n}\n\nfn draw_k3(k_dim: Int, span: Int, t: Int) -> List(Path) {\n  case k_dim {\n    0 -> [\n      seg(p3(0 - 6, 0 - 6, 0), p3(6, 6, 0), t, 6),\n      seg(p3(0 - 6, 6, 0), p3(6, 0 - 6, 0), t, 6),\n    ]\n    1 -> [seg(p3(0 - span, 0, 0), p3(span, 0, 0), t, 6)]\n    2 -> [\n      seg(p3(0 - span, 0 - span, 0), p3(span, 0 - span, 0), t, 6),\n      seg(p3(span, 0 - span, 0), p3(span, span, 0), t, 6),\n      seg(p3(span, span, 0), p3(0 - span, span, 0), t, 6),\n      seg(p3(0 - span, span, 0), p3(0 - span, 0 - span, 0), t, 6),\n    ]\n    _ -> k_ball3(0, 0, 0, span, t)\n  }\n}\n\n/// Violet K ball (thickness 6). Cover balls use light_ball3 (thickness 2).\nfn k_ball3(cx: Int, cy: Int, cz: Int, r: Int, t: Int) -> List(Path) {\n  list.flatten([\n    k_ring3(0, cx, cy, cz, r, 0, 8, t),\n    k_ring3(1, cx, cy, cz, r, 0, 8, t),\n  ])\n}\n\nfn k_ring3(plane: Int, cx: Int, cy: Int, cz: Int, r: Int, i: Int, n: Int, t: Int) -> List(Path) {\n  case i >= n {\n    True -> []\n    False -> {\n      let a = plane_pt(plane, cx, cy, cz, r, i, n)\n      let b = plane_pt(plane, cx, cy, cz, r, i + 1, n)\n      [seg(a, b, t, 6), ..k_ring3(plane, cx, cy, cz, r, i + 1, n, t)]\n    }\n  }\n}\n\nfn light_ball3(cx: Int, cy: Int, cz: Int, r: Int, t: Int) -> List(Path) {\n  list.flatten([\n    ring3(0, cx, cy, cz, r, 0, 8, t),\n    ring3(1, cx, cy, cz, r, 0, 8, t),\n  ])\n}\n\nfn abs_i(n: Int) -> Int {\n  case n < 0 {\n    True -> 0 - n\n    False -> n\n  }\n}\n\nfn max2(a: Int, b: Int) -> Int {\n  case a > b {\n    True -> a\n    False -> b\n  }\n}\n\nfn min2(a: Int, b: Int) -> Int {\n  case a < b {\n    True -> a\n    False -> b\n  }\n}\n\nfn hyp(a: Int, b: Int) -> Int {\n  let aa = abs_i(a)\n  let bb = abs_i(b)\n  max2(aa, bb) + min2(aa, bb) * 3 / 4\n}\n\n/// Disk/ball K: larger ring. Square K: smaller ring so corners fit in M.\nfn cover_rho3(sets: Int, span: Int, k_dim: Int) -> Int {\n  case k_dim {\n    2 ->\n      case sets {\n        1 -> 0\n        2 -> span / 5\n        3 -> span / 5\n        4 -> span / 5\n        _ -> span / 2\n      }\n    _ ->\n      case sets {\n        1 -> 0\n        2 -> span * 2 / 5\n        _ -> span / 2\n      }\n  }\n}\n\nfn cover3_cx(i: Int, sets: Int, k_dim: Int, span: Int) -> Int {\n  case k_dim {\n    0 -> {\n      let ring = 24 + sets * 2\n      let ang = case sets {\n        1 -> 0\n        _ -> i * 32 / sets\n      }\n      ring * unit_cos(ang) / 1000\n    }\n    1 -> {\n      let step = 2 * span / sets\n      0 - span + i * step + step / 2\n    }\n    _ -> {\n      let rho = cover_rho3(sets, span, k_dim)\n      let ang = case sets {\n        1 -> 0\n        _ -> i * 32 / sets\n      }\n      rho * unit_cos(ang) / 1000\n    }\n  }\n}\n\nfn cover3_cy(i: Int, sets: Int, k_dim: Int, span: Int) -> Int {\n  case k_dim {\n    0 -> {\n      let ring = 24 + sets * 2\n      let ang = case sets {\n        1 -> 0\n        _ -> i * 32 / sets\n      }\n      ring * unit_sin(ang) / 1000\n    }\n    1 -> 0\n    _ -> {\n      let rho = cover_rho3(sets, span, k_dim)\n      let ang = case sets {\n        1 -> 0\n        _ -> i * 32 / sets\n      }\n      rho * unit_sin(ang) / 1000\n    }\n  }\n}\n\nfn cover3_cz(i: Int, sets: Int, k_dim: Int, span: Int) -> Int {\n  case k_dim < 3 {\n    True -> 0\n    False -> {\n      let rho = cover_rho3(sets, span, k_dim)\n      case sets {\n        1 -> 0\n        _ -> rho * unit_cos(i * 32 / sets + 8) / 2000\n      }\n    }\n  }\n}\n\nfn cover3_radius(sets: Int, k_dim: Int, span: Int, half: Int, cx: Int, cy: Int, cz: Int) -> Int {\n  let r_want = case k_dim {\n    0 -> {\n      let ring = 24 + sets * 2\n      ring + 32\n    }\n    1 -> span / sets + 28\n    2 -> {\n      let rho = cover_rho3(sets, span, k_dim)\n      case sets {\n        1 -> hyp(span, span) + 4\n        _ -> hyp(span, span) - rho / 2 + 12\n      }\n    }\n    _ -> {\n      let rho = cover_rho3(sets, span, k_dim)\n      case sets {\n        1 -> span + 12\n        _ -> span + rho / 2 + 28\n      }\n    }\n  }\n  let reach = max2(max2(abs_i(cx), abs_i(cy)), abs_i(cz))\n  let r_max = half - reach - 4\n  case r_want > r_max {\n    True -> r_max\n    False -> r_want\n  }\n}\n\nfn cover3(i: Int, sets: Int, k_dim: Int, span: Int, half: Int) -> List(Path) {\n  case i >= sets {\n    True -> []\n    False -> {\n      let cx = cover3_cx(i, sets, k_dim, span)\n      let cy = cover3_cy(i, sets, k_dim, span)\n      let cz = cover3_cz(i, sets, k_dim, span)\n      let r = cover3_radius(sets, k_dim, span, half, cx, cy, cz)\n      list.append(\n        light_ball3(cx, cy, cz, r, i * 3 + 10),\n        cover3(i + 1, sets, k_dim, span, half),\n      )\n    }\n  }\n}\n" + geom;

const cover_2d = "fn draw(shape_slider: Int) -> List(Path) {\n  let case_param = 40\n  let half = 420\n  let k_dim = case_param\n  let max_sets = 12\n  let sets = 1 + shape_slider * { max_sets - 1 } / 100\n  // Leave room so a single cover ball of radius ≈ span still fits in M.\n  let span = half * 2 / 3\n  list.flatten([\n    square_frame(half, 0),\n    glyph_m(Point(-470, -470), 14, 2),\n    draw_k2(k_dim, span, 2),\n    glyph_k(Point(-470, 40), 14, 6),\n    cover2(0, sets, k_dim, span, half),\n  ])\n}\n\nfn draw_k2(k_dim: Int, span: Int, t: Int) -> List(Path) {\n  case k_dim {\n    0 -> [\n      seg(Point(0 - 6, 0 - 6), Point(6, 6), t, 6),\n      seg(Point(0 - 6, 6), Point(6, 0 - 6), t, 6),\n    ]\n    1 -> [\n      seg(Point(0 - span, 0), Point(span, 0), t, 6),\n      seg(Point(0 - span, -12), Point(0 - span, 12), t, 6),\n      seg(Point(span, -12), Point(span, 12), t, 6),\n    ]\n    _ -> list.flatten([\n      circle(Point(0, 0), span, t, 6),\n      circle(Point(0, 0), span * 2 / 3, t + 1, 6),\n      circle(Point(0, 0), span / 3, t + 2, 6),\n      [seg(Point(0 - span, 0), Point(span, 0), t + 3, 6)],\n      [seg(Point(0, 0 - span), Point(0, span), t + 4, 6)],\n    ])\n  }\n}\n\nfn abs_i(n: Int) -> Int {\n  case n < 0 {\n    True -> 0 - n\n    False -> n\n  }\n}\n\nfn max2(a: Int, b: Int) -> Int {\n  case a > b {\n    True -> a\n    False -> b\n  }\n}\n\n/// Ring radius for disk-K covers: small enough that max-in-M balls still cover K.\nfn cover_rho(sets: Int, span: Int) -> Int {\n  case sets {\n    1 -> 0\n    2 -> span * 2 / 5\n    _ -> span / 2\n  }\n}\n\n/// Exactly `sets` centers: point → ring; segment → along K; disk → ring inside K.\nfn cover_xy(i: Int, sets: Int, k_dim: Int, span: Int) -> Point {\n  case k_dim {\n    0 -> {\n      let ring = 28 + sets * 2\n      let ang = case sets {\n        1 -> 0\n        _ -> i * 32 / sets\n      }\n      Point(ring * unit_cos(ang) / 1000, ring * unit_sin(ang) / 1000)\n    }\n    1 -> {\n      let step = 2 * span / sets\n      Point(0 - span + i * step + step / 2, 0)\n    }\n    _ -> {\n      let rho = cover_rho(sets, span)\n      let ang = case sets {\n        1 -> 0\n        _ -> i * 32 / sets\n      }\n      Point(rho * unit_cos(ang) / 1000, rho * unit_sin(ang) / 1000)\n    }\n  }\n}\n\nfn cover_radius(i: Int, sets: Int, k_dim: Int, span: Int, half: Int, c: Point) -> Int {\n  let r_want = case k_dim {\n    0 -> {\n      let ring = 28 + sets * 2\n      ring + 36\n    }\n    1 -> span / sets + 28\n    _ -> {\n      let rho = cover_rho(sets, span)\n      case sets {\n        1 -> span + 8\n        _ -> span + rho / 2 + 24\n      }\n    }\n  }\n  let reach = max2(abs_i(c.x), abs_i(c.y))\n  // Hard cap: every Uᵢ stays strictly inside the square frame M.\n  let r_max = half - reach - 4\n  case r_want > r_max {\n    True -> r_max\n    False -> r_want\n  }\n}\n\nfn cover2(i: Int, sets: Int, k_dim: Int, span: Int, half: Int) -> List(Path) {\n  case i >= sets {\n    True -> []\n    False -> {\n      let c = cover_xy(i, sets, k_dim, span)\n      let r = cover_radius(i, sets, k_dim, span, half, c)\n      list.append(\n        list.append(circle(c, r, i * 3 + 8, 2), glyph_u(Point(c.x - 4, c.y - r - 22), 10, i * 3 + 10)),\n        cover2(i + 1, sets, k_dim, span, half),\n      )\n    }\n  }\n}\n" + geom;

const ball_4d = "fn draw(shape_slider: Int) -> List(Path) {\n  let case_param = 40\n  let center_x = 0\n  let center_y = 0\n  let center_z = 0\n  let center_w = 0\n  let cx = center_x\n  let cy = center_y\n  let cz = center_z\n  let cw = center_w\n  let half = 200\n  let r_want = 35 + shape_slider * 2\n  let r = case r_want > half {\n    True -> half\n    False -> r_want\n  }\n  list.flatten([\n    tesseract_frame(half, 0),\n    glyph_m(Point(-440, -380), 14, 2),\n    sphere4(cx, cy, cz, cw, r, 8),\n    [seg(p4(cx, cy, cz, cw), p4(cx + r, cy, cz, cw), 12, 2)],\n    glyph_x(p4(cx, cy, cz, cw), 6, 14),\n    glyph_u(p4(cx + r + 50, cy - r - 36, cz, cw), 14, 16),\n    glyph_e(p4(cx + r / 2, cy + 22, cz, cw), 10, 18),\n  ])\n}\n" + geom;

const ball_3d = "fn draw(shape_slider: Int) -> List(Path) {\n  let case_param = 40\n  let center_x = 0\n  let center_y = 0\n  let center_z = 0\n  let center_w = 0\n  let cx = center_x\n  let cy = center_y\n  let cz = center_z\n  let half = 280\n  let r_want = 40 + shape_slider * 2\n  let r = case r_want > half {\n    True -> half\n    False -> r_want\n  }\n  list.flatten([\n    cube_frame(half, 0),\n    glyph_m(Point(-420, -360), 14, 2),\n    sphere3(cx, cy, cz, r, 8),\n    [seg(p3(cx, cy, cz), p3(cx + r, cy, cz), 12, 2)],\n    glyph_x(p3(cx, cy, cz), 6, 14),\n    glyph_u(p3(cx + r + 55, cy - r - 40, cz), 14, 16),\n    glyph_e(p3(cx + r / 2, cy + 24, cz), 10, 18),\n  ])\n}\n" + geom;

const ball_2d = "fn draw(shape_slider: Int) -> List(Path) {\n  let case_param = 40\n  let center_x = 0\n  let center_y = 0\n  let center_z = 0\n  let center_w = 0\n  let cx = center_x\n  let cy = center_y\n  let half = 420\n  let r_want = 50 + shape_slider * 3\n  let r = case r_want > half {\n    True -> half\n    False -> r_want\n  }\n  list.flatten([\n    square_frame(half, 0),\n    glyph_m(Point(-470, -470), 14, 2),\n    circle(Point(cx, cy), r, 6, 2),\n    [seg(Point(cx, cy), Point(cx + r, cy), 8, 2)],\n    glyph_x(Point(cx, cy), 6, 10),\n    glyph_u(Point(cx + r + 48, cy - r - 36), 14, 12),\n    glyph_e(Point(cx + r / 2 - 6, cy + 22), 10, 14),\n  ])\n}\n" + geom;

/**
 * All built-in topology visualizations, in picker order.
 */
export const concepts = /* @__PURE__ */ listPrepend(
  /* @__PURE__ */ new Concept(
    "topo_metric_ball",
    "r-neighborhoods",
    "ε radius",
    "",
    "open ball U = B(x, ε) = { y ∈ M : d(x,y) < ε }. grow ε; drag to move the center (stays inside M; growing ε pushes the center inward). in 3D/4D, drag near the ball to move it and drag elsewhere to orbit. discrete: M is a lattice tiling the frame — click any point to choose x; ε ≤ 1 gives U = {x}, ε > 1 gives U = M. hausdorff: U = A^ε around a compact seed A.",
    /* @__PURE__ */ listPrepend(
      /* @__PURE__ */ new LegendEntry("M", "ambient metric space"),
      listPrepend(
        /* @__PURE__ */ new LegendEntry("U", "open ball B(x,ε) / A^ε"),
        listPrepend(
          /* @__PURE__ */ new LegendEntry(
            "x / A",
            "center point or compact seed",
          ),
          listPrepend(
            /* @__PURE__ */ new LegendEntry("ε", "radius"),
            $List$Empty$const,
          ),
        ),
      ),
    ),
    ball_2d,
    ball_3d,
    ball_4d,
  ),
  listPrepend(
    /* @__PURE__ */ new Concept(
      "topo_open_cover",
      "open covers & compactness",
      "sets in cover",
      "dim K",
      "compact K ⊂ M: every open cover has a finite subcover. cover sets Uᵢ stay inside M; the sets slider runs from 1 to as many as the drawing can handle. dim K is the dimension of the compact seed (0, 1, …, ambient dimension). discrete: same tiled lattice as r-neighborhoods — violet K by dim, orange singleton Uᵢ on K (no Euclidean circles). hausdorff: cover of a continuum by set-neighborhoods.",
      /* @__PURE__ */ listPrepend(
        /* @__PURE__ */ new LegendEntry("M", "ambient metric space"),
        listPrepend(
          /* @__PURE__ */ new LegendEntry("K", "compact set (dim from slider)"),
          listPrepend(
            /* @__PURE__ */ new LegendEntry("Uᵢ", "open sets covering K"),
            $List$Empty$const,
          ),
        ),
      ),
      cover_2d,
      cover_3d,
      cover_4d,
    ),
    listPrepend(
      /* @__PURE__ */ new Concept(
        "topo_connectedness",
        "connectedness",
        "joined",
        "component size",
        "M is disconnected if it is the union of two nonempty disjoint open sets. apart: U ∩ V = ∅. joined: the sets overlap, so a path can run through U ∪ V. case scales the components. (Discrete metric omitted: singletons are clopen, so |M|≥2 is always disconnected.)",
        /* @__PURE__ */ listPrepend(
          /* @__PURE__ */ new LegendEntry("M", "ambient metric space"),
          listPrepend(
            /* @__PURE__ */ new LegendEntry("U, V", "open sets"),
            listPrepend(
              /* @__PURE__ */ new LegendEntry(
                "joined",
                "U ∩ V ≠ ∅ (path-connected union)",
              ),
              $List$Empty$const,
            ),
          ),
        ),
        conn_2d,
        conn_3d,
        conn_4d,
      ),
      listPrepend(
        /* @__PURE__ */ new Concept(
          "topo_limit_point",
          "sequences & limits",
          "terms shown",
          "ε for B(x,ε)",
          "xₙ → x means: for every ε > 0 there is N so that n ≥ N ⇒ xₙ ∈ B(x,ε). Euclidean: terms approach x by repeated distance-halving with a nested ball per term (no sliders). discrete: M is the full lattice; switch diverges (many lattice points) vs converges (eventually constant = one point). hausdorff: sequence of compact sets Aₙ → K in d_H by repeated halving of excess radius.",
          /* @__PURE__ */ listPrepend(
            /* @__PURE__ */ new LegendEntry("M", "ambient metric space"),
            listPrepend(
              /* @__PURE__ */ new LegendEntry(
                "x / K",
                "limit point or compact set",
              ),
              listPrepend(
                /* @__PURE__ */ new LegendEntry(
                  "xₙ / Aₙ",
                  "sequence terms (points or compact sets)",
                ),
                listPrepend(
                  /* @__PURE__ */ new LegendEntry(
                    "Uₖ",
                    "nested ball / set neighborhood",
                  ),
                  $List$Empty$const,
                ),
              ),
            ),
          ),
          limit_2d,
          limit_3d,
          limit_4d,
        ),
        listPrepend(
          /* @__PURE__ */ new Concept(
            "topo_continuity",
            "continuity (ε–δ)",
            "ε height",
            "point a",
            "f: M → N continuous at a: for every ε > 0 there is δ > 0 so that d_M(x,a) < δ ⇒ d_N(f(x),f(a)) < ε. M and N are drawn as separate metric spaces (dims 1/2/3). scrub ε and move a. (Discrete omitted: on a discrete domain every map is continuous.) hausdorff: images of compact seeds with an ε-neighborhood.",
            /* @__PURE__ */ listPrepend(
              /* @__PURE__ */ new LegendEntry("M", "domain metric space"),
              listPrepend(
                /* @__PURE__ */ new LegendEntry("N", "codomain metric space"),
                listPrepend(
                  /* @__PURE__ */ new LegendEntry("f", "map M → N"),
                  listPrepend(
                    /* @__PURE__ */ new LegendEntry(
                      "δ",
                      "tolerance in M (orange, marked ends)",
                    ),
                    listPrepend(
                      /* @__PURE__ */ new LegendEntry(
                        "ε",
                        "tolerance in N (green, marked ends)",
                      ),
                      $List$Empty$const,
                    ),
                  ),
                ),
              ),
            ),
            cont_2d,
            cont_3d,
            cont_4d,
          ),
          listPrepend(
            /* @__PURE__ */ new Concept(
              "topo_closure",
              "closure & boundary",
              "open / closed",
              "radius",
              "switch open vs closed. two sequences: one → interior limit I (always in the set), one → boundary limit L. open ⇒ L omitted; closed ⇒ L drawn. Euclidean: points. Hausdorff: compact sets in d_H (nested disks/spheres; d_H = |radius gap|). Discrete omitted (every set is clopen).",
              /* @__PURE__ */ listPrepend(
                /* @__PURE__ */ new LegendEntry(
                  "M",
                  "ambient space (Euclidean) / of compact sets (Hausdorff)",
                ),
                listPrepend(
                  /* @__PURE__ */ new LegendEntry("U / F", "open or closed set"),
                  listPrepend(
                    /* @__PURE__ */ new LegendEntry(
                      "→ I",
                      "interior sequence (green)",
                    ),
                    listPrepend(
                      /* @__PURE__ */ new LegendEntry(
                        "→ L",
                        "boundary sequence",
                      ),
                      listPrepend(
                        /* @__PURE__ */ new LegendEntry(
                          "L",
                          "boundary limit: drawn only when closed",
                        ),
                        $List$Empty$const,
                      ),
                    ),
                  ),
                ),
              ),
              closure_2d,
              closure_3d,
              closure_4d,
            ),
            $List$Empty$const,
          ),
        ),
      ),
    ),
  ),
);

const pitch_sentinel = "fn view_pitch() -> Int { 0 }";

const yaw_sentinel = "fn view_yaw() -> Int { 0 }";

const center_w_sentinel = "let center_w = 0";

const center_z_sentinel = "let center_z = 0";

const center_y_sentinel = "let center_y = 0";

const center_x_sentinel = "let center_x = 0";

/**
 * Sentinel value for the drawing dropdown's single topology entry.
 */
export const drawing_option = "topology";

export function dimension_value(dim) {
  if (dim instanceof Dim2) {
    return "2";
  } else if (dim instanceof Dim3) {
    return "3";
  } else {
    return "4";
  }
}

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
 * Draw-function source for concept × dimension × metric.
 * Keeps the case_param sentinel so the app can inject the live case at eval
 * time (scrubbing case must not remount / restart the drawing).
 */
export function source_for(concept, dim, metric, _) {
  if (metric instanceof Euclidean) {
    return euclid_source(concept, dim);
  } else if (metric instanceof Discrete) {
    return $topology_metrics.discrete(concept.name, dimension_value(dim));
  } else {
    return $topology_metrics.hausdorff(concept.name, dimension_value(dim));
  }
}

/**
 * Inject the live case slider into a topology / function-space source.
 */
export function with_case(source, case_val) {
  return $string.replace(
    source,
    case_sentinel,
    "let case_param = " + $int.to_string(case_val),
  );
}

/**
 * #(name, source) pairs for seeding (default 2D Euclidean, case 40).
 */
export function library_entries() {
  return $list.map(
    concepts,
    (c) => {
      return [
        c.name,
        source_for(c, Dimension$Dim2$const, Metric$Euclidean$const, 40),
      ];
    },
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
      "topo_metric_ball",
      "r-neighborhoods",
      "ε radius",
      "center shift",
      "",
      $List$Empty$const,
      ball_2d,
      ball_3d,
      ball_4d,
    );
  } else {
    let c = $.head;
    return c;
  }
}

export function parse_metric(raw) {
  if (raw === "discrete") {
    return Metric$Discrete$const;
  } else if (raw === "hausdorff") {
    return Metric$Hausdorff$const;
  } else {
    return Metric$Euclidean$const;
  }
}

export function metric_value(metric) {
  if (metric instanceof Euclidean) {
    return "euclidean";
  } else if (metric instanceof Discrete) {
    return "discrete";
  } else {
    return "hausdorff";
  }
}

export function metric_label(metric) {
  if (metric instanceof Euclidean) {
    return "euclidean";
  } else if (metric instanceof Discrete) {
    return "discrete";
  } else {
    return "hausdorff";
  }
}

export function metric_blurb(metric) {
  if (metric instanceof Euclidean) {
    return "d₂ euclidean metric";
  } else if (metric instanceof Discrete) {
    return "d(x,y)=0 if x=y else 1";
  } else {
    return "d_H on compact regions (ε-neighborhoods of sets)";
  }
}

/**
 * Metrics offered for a concept. Discrete is omitted for connectedness:
 * any singleton is clopen, so |M|≥2 is always disconnected.
 */
export function metrics_for(concept) {
  let $ = concept.name;
  if ($ === "topo_connectedness") {
    return listPrepend(
      Metric$Euclidean$const,
      listPrepend(Metric$Hausdorff$const, $List$Empty$const),
    );
  } else if ($ === "topo_continuity") {
    return listPrepend(
      Metric$Euclidean$const,
      listPrepend(Metric$Hausdorff$const, $List$Empty$const),
    );
  } else if ($ === "topo_closure") {
    return listPrepend(
      Metric$Euclidean$const,
      listPrepend(Metric$Hausdorff$const, $List$Empty$const),
    );
  } else {
    return listPrepend(
      Metric$Euclidean$const,
      listPrepend(
        Metric$Discrete$const,
        listPrepend(Metric$Hausdorff$const, $List$Empty$const),
      ),
    );
  }
}

export function metric_allowed(concept, metric) {
  return $list.contains(metrics_for(concept), metric);
}

export function clamp_metric(concept, metric) {
  let $ = metric_allowed(concept, metric);
  if ($) {
    return metric;
  } else {
    return Metric$Euclidean$const;
  }
}

/**
 * Which primary control to show for a concept under the current metric.
 */
export function shape_control(concept, metric) {
  let $ = concept.name;
  if ($ === "topo_connectedness") {
    return new Binary("apart", "joined");
  } else if ($ === "topo_metric_ball" && metric instanceof Discrete) {
    return new Binary("ε ≤ 1", "ε > 1");
  } else if ($ === "topo_limit_point") {
    if (metric instanceof Euclidean) {
      return ShapeControl$Hidden$const;
    } else if (metric instanceof Discrete) {
      return new Binary("diverges", "converges");
    } else {
      return ShapeControl$Hidden$const;
    }
  } else if ($ === "topo_closure") {
    return new Binary("open", "closed");
  } else {
    return new Continuous(concept.slider_label);
  }
}

/**
 * True when the primary control is a binary switch (shape_slider 0 vs 100).
 */
export function uses_switch(concept, metric) {
  let $ = shape_control(concept, metric);
  if ($ instanceof Continuous) {
    return false;
  } else if ($ instanceof Binary) {
    return true;
  } else {
    return false;
  }
}

/**
 * Whether the secondary case slider should appear.
 */
export function shows_case_slider(concept, metric) {
  let $ = concept.name;
  if (metric instanceof Euclidean) {
    if ($ === "topo_limit_point") {
      return false;
    } else {
      return concept.case_label !== "";
    }
  } else if (metric instanceof Discrete) {
    if ($ === "topo_limit_point") {
      return false;
    } else {
      return concept.case_label !== "";
    }
  } else if ($ === "topo_limit_point") {
    return false;
  } else {
    return concept.case_label !== "";
  }
}

/**
 * Inclusive bounds for the primary shape slider under this concept/metric.
 */
export function shape_slider_bounds(concept, metric) {
  let $ = concept.name;
  if (metric instanceof Discrete && $ === "topo_open_cover") {
    return [1, 5];
  } else {
    return [0, 100];
  }
}

export function clamp_shape_slider(concept, metric, value) {
  let $ = shape_slider_bounds(concept, metric);
  let lo = $[0];
  let hi = $[1];
  let $1 = value < lo;
  if ($1) {
    return lo;
  } else {
    let $2 = value > hi;
    if ($2) {
      return hi;
    } else {
      return value;
    }
  }
}

export function parse_dimension(raw) {
  if (raw === "3") {
    return Dimension$Dim3$const;
  } else if (raw === "4") {
    return Dimension$Dim4$const;
  } else {
    return Dimension$Dim2$const;
  }
}

export function dimension_label(dim) {
  if (dim instanceof Dim2) {
    return "2d";
  } else if (dim instanceof Dim3) {
    return "3d";
  } else {
    return "4d";
  }
}

/**
 * Dimension picker label; continuity uses 1d/2d/3d (M and N of that dim).
 */
export function dimension_label_for(concept, dim) {
  let $ = concept.name;
  if ($ === "topo_continuity") {
    if (dim instanceof Dim2) {
      return "1d";
    } else if (dim instanceof Dim3) {
      return "2d";
    } else {
      return "3d";
    }
  } else {
    return dimension_label(dim);
  }
}

export function dimension_blurb(dim) {
  if (dim instanceof Dim2) {
    return "viewing M ⊂ ℝ² — scroll to zoom";
  } else if (dim instanceof Dim3) {
    return "viewing M ⊂ ℝ³ — drag to orbit, scroll to zoom";
  } else {
    return "viewing M ⊂ ℝ⁴ — drag to orbit, scroll to zoom; w−/w+ cubes colored apart";
  }
}

/**
 * Continuity shows separate M and N of dim 1/2/3 (picker still Dim2/3/4).
 */
export function dimension_blurb_for(concept, dim) {
  let $ = concept.name;
  if ($ === "topo_continuity") {
    if (dim instanceof Dim2) {
      return "M, N ⊂ ℝ¹ — scroll to zoom";
    } else if (dim instanceof Dim3) {
      return "M, N ⊂ ℝ² — scroll to zoom";
    } else {
      return "M, N ⊂ ℝ³ — drag to orbit, scroll to zoom";
    }
  } else {
    return dimension_blurb(dim);
  }
}

/**
 * Continuity only orbits when showing 3D M and N (picker Dim4).
 */
export function continuity_orbits(dim) {
  if (dim instanceof Dim4) {
    return true;
  } else {
    return false;
  }
}

function angle_index(degrees) {
  let d = ((degrees % 360) + 360) % 360;
  return globalThis.Math.trunc((d * 32) / 360);
}

/**
 * Bake orbit angles into the shared geom helpers (yaw/pitch in degrees).
 */
export function with_view(source, yaw, pitch) {
  let yk = angle_index(yaw);
  let pk = angle_index(pitch);
  let _pipe = source;
  let _pipe$1 = $string.replace(
    _pipe,
    yaw_sentinel,
    ("fn view_yaw() -> Int { " + $int.to_string(yk)) + " }",
  );
  return $string.replace(
    _pipe$1,
    pitch_sentinel,
    ("fn view_pitch() -> Int { " + $int.to_string(pk)) + " }",
  );
}

/**
 * Bake the draggable neighborhood center into r-neighborhood sources.
 */
export function with_center(source, cx, cy, cz, cw) {
  let _pipe = source;
  let _pipe$1 = $string.replace(
    _pipe,
    center_x_sentinel,
    "let center_x = " + $int.to_string(cx),
  );
  let _pipe$2 = $string.replace(
    _pipe$1,
    center_y_sentinel,
    "let center_y = " + $int.to_string(cy),
  );
  let _pipe$3 = $string.replace(
    _pipe$2,
    center_z_sentinel,
    "let center_z = " + $int.to_string(cz),
  );
  return $string.replace(
    _pipe$3,
    center_w_sentinel,
    "let center_w = " + $int.to_string(cw),
  );
}

/**
 * True when this concept hides the case slider and uses canvas drag instead.
 */
export function uses_center_drag(concept) {
  return concept.name === "topo_metric_ball";
}

/**
 * Open-cover case scrubber is set-dimension 0…ambient dim (not 0–100).
 */
export function uses_set_dimension(concept) {
  return concept.name === "topo_open_cover";
}

/**
 * Max dim K for open covers (= ambient dimension).
 */
export function cover_dim_max(dim) {
  if (dim instanceof Dim2) {
    return 2;
  } else if (dim instanceof Dim3) {
    return 3;
  } else {
    return 4;
  }
}

export function clamp_cover_dim(case_val, dim) {
  let max = cover_dim_max(dim);
  let $ = case_val < 0;
  if ($) {
    return 0;
  } else {
    let $1 = case_val > max;
    if ($1) {
      return max;
    } else {
      return case_val;
    }
  }
}

/**
 * Half-extent of the ambient frame M for r-neighborhoods (drawing coords).
 */
export function space_half(dim) {
  if (dim instanceof Dim2) {
    return 420;
  } else if (dim instanceof Dim3) {
    return 280;
  } else {
    return 200;
  }
}

/**
 * Outer radius of U for the current metric / ε slider (capped to fit in M).
 */
export function neighborhood_radius(metric, dim, shape) {
  if (metric instanceof Euclidean) {
    let _block;
    if (dim instanceof Dim2) {
      _block = 50 + shape * 3;
    } else if (dim instanceof Dim3) {
      _block = 40 + shape * 2;
    } else {
      _block = 35 + shape * 2;
    }
    let raw = _block;
    let half = space_half(dim);
    let $ = raw > half;
    if ($) {
      return half;
    } else {
      return raw;
    }
  } else if (metric instanceof Discrete) {
    if (dim instanceof Dim2) {
      return 36;
    } else if (dim instanceof Dim3) {
      return 40;
    } else {
      return 40;
    }
  } else {
    let _block;
    if (dim instanceof Dim2) {
      _block = (70 + 18) + shape * 2;
    } else if (dim instanceof Dim3) {
      _block = (55 + 16) + shape;
    } else {
      _block = (48 + 14) + (globalThis.Math.trunc(shape / 2));
    }
    let outer = _block;
    let half = space_half(dim);
    let $ = outer > half;
    if ($) {
      return half;
    } else {
      return outer;
    }
  }
}

function clamp_coord(n, lim) {
  let $ = n < (0 - lim);
  if ($) {
    return 0 - lim;
  } else {
    let $1 = n > lim;
    if ($1) {
      return lim;
    } else {
      return n;
    }
  }
}

/**
 * Lattice size for discrete r-neighborhoods: #(n, step), origin-centered,
 * tiling out to the ambient frame. 3D/4D stay coarse enough for the
 * interpreter's recursion / step limits (n³ / n⁴ points).
 */
export function discrete_lattice(dim) {
  if (dim instanceof Dim2) {
    return [15, 60];
  } else if (dim instanceof Dim3) {
    return [5, 140];
  } else {
    return [3, 200];
  }
}

function snap_to_lattice(v, n, step) {
  let x0 = 0 - (globalThis.Math.trunc(((n - 1) * step) / 2));
  let half = globalThis.Math.trunc(step / 2);
  let _block;
  let $ = v >= x0;
  if ($) {
    _block = divideInt(((v - x0) + half), step);
  } else {
    _block = 0;
  }
  let raw = _block;
  let _block$1;
  let $1 = raw > (n - 1);
  if ($1) {
    _block$1 = n - 1;
  } else {
    _block$1 = raw;
  }
  let i = _block$1;
  return x0 + i * step;
}

/**
 * Keep the neighborhood inside M: |cᵢ| + radius ≤ space half-extent per axis.
 * Discrete: snap x onto the finite lattice (hop between points of M).
 */
export function clamp_neighborhood_center(cx, cy, cz, cw, metric, dim, shape) {
  if (metric instanceof Discrete) {
    let $ = discrete_lattice(dim);
    let n = $[0];
    let step = $[1];
    if (dim instanceof Dim2) {
      return [snap_to_lattice(cx, n, step), snap_to_lattice(cy, n, step), 0, 0];
    } else if (dim instanceof Dim3) {
      return [
        snap_to_lattice(cx, n, step),
        snap_to_lattice(cy, n, step),
        snap_to_lattice(cz, n, step),
        0,
      ];
    } else {
      return [
        snap_to_lattice(cx, n, step),
        snap_to_lattice(cy, n, step),
        snap_to_lattice(cz, n, step),
        snap_to_lattice(cw, n, step),
      ];
    }
  } else {
    let half = space_half(dim);
    let r = neighborhood_radius(metric, dim, shape);
    let _block;
    let $ = half > r;
    if ($) {
      _block = half - r;
    } else {
      _block = 0;
    }
    let lim = _block;
    if (dim instanceof Dim2) {
      return [clamp_coord(cx, lim), clamp_coord(cy, lim), 0, 0];
    } else if (dim instanceof Dim3) {
      return [
        clamp_coord(cx, lim),
        clamp_coord(cy, lim),
        clamp_coord(cz, lim),
        0,
      ];
    } else {
      return [
        clamp_coord(cx, lim),
        clamp_coord(cy, lim),
        clamp_coord(cz, lim),
        clamp_coord(cw, lim),
      ];
    }
  }
}
