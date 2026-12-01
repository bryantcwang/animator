//// Point-set topology concept drawings across 2D / 3D / 4D (projected to the
//// canvas), with mathematical labels (M, U, …) and a short legend for the UI.

import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string
import topology_metrics

/// Sentinel value for the drawing dropdown's single topology entry.
pub const drawing_option = "topology"

/// Ambient dimension for topology visualizations (higher dims are projected).
pub type Dimension {
  Dim2
  Dim3
  Dim4
}

/// Which metric equips the ambient space M.
pub type Metric {
  Euclidean
  Discrete
  Hausdorff
}

/// One legend row: mathematical symbol and its meaning.
pub type LegendEntry {
  LegendEntry(symbol: String, meaning: String)
}

/// One topology concept available in the concept picker.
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

/// All built-in topology visualizations, in picker order.
pub const concepts = [
  Concept(
    "topo_metric_ball",
    "r-neighborhoods",
    "ε radius",
    "",
    "open ball U = B(x, ε) = { y ∈ M : d(x,y) < ε }. grow ε; drag to move the center (stays inside M; growing ε pushes the center inward). in 3D/4D, drag near the ball to move it and drag elsewhere to orbit. discrete: M is a lattice tiling the frame — click any point to choose x; ε ≤ 1 gives U = {x}, ε > 1 gives U = M. hausdorff: U = A^ε around a compact seed A.",
    [
      LegendEntry("M", "ambient metric space"),
      LegendEntry("U", "open ball B(x,ε) / A^ε"),
      LegendEntry("x / A", "center point or compact seed"),
      LegendEntry("ε", "radius"),
    ],
    ball_2d,
    ball_3d,
    ball_4d,
  ),
  Concept(
    "topo_open_cover",
    "open covers & compactness",
    "sets in cover",
    "dim K",
    "compact K ⊂ M: every open cover has a finite subcover. cover sets Uᵢ stay inside M; the sets slider runs from 1 to as many as the drawing can handle. dim K is the dimension of the compact seed (0, 1, …, ambient dimension). discrete: same tiled lattice as r-neighborhoods — violet K by dim, orange singleton Uᵢ on K (no Euclidean circles). hausdorff: cover of a continuum by set-neighborhoods.",
    [
      LegendEntry("M", "ambient metric space"),
      LegendEntry("K", "compact set (dim from slider)"),
      LegendEntry("Uᵢ", "open sets covering K"),
    ],
    cover_2d,
    cover_3d,
    cover_4d,
  ),
  Concept(
    "topo_connectedness",
    "connectedness",
    "joined",
    "component size",
    "M is disconnected if it is the union of two nonempty disjoint open sets. apart: U ∩ V = ∅. joined: the sets overlap, so a path can run through U ∪ V. case scales the components. (Discrete metric omitted: singletons are clopen, so |M|≥2 is always disconnected.)",
    [
      LegendEntry("M", "ambient metric space"),
      LegendEntry("U, V", "open sets"),
      LegendEntry("joined", "U ∩ V ≠ ∅ (path-connected union)"),
    ],
    conn_2d,
    conn_3d,
    conn_4d,
  ),
  Concept(
    "topo_limit_point",
    "sequences & limits",
    "terms shown",
    "ε for B(x,ε)",
    "xₙ → x means: for every ε > 0 there is N so that n ≥ N ⇒ xₙ ∈ B(x,ε). Euclidean: terms approach x by repeated distance-halving with a nested ball per term (no sliders). discrete: M is the full lattice; switch diverges (many lattice points) vs converges (eventually constant = one point). hausdorff: sequence of compact sets Aₙ → K in d_H by repeated halving of excess radius.",
    [
      LegendEntry("M", "ambient metric space"),
      LegendEntry("x / K", "limit point or compact set"),
      LegendEntry("xₙ / Aₙ", "sequence terms (points or compact sets)"),
      LegendEntry("Uₖ", "nested ball / set neighborhood"),
    ],
    limit_2d,
    limit_3d,
    limit_4d,
  ),
  Concept(
    "topo_continuity",
    "continuity (ε–δ)",
    "ε height",
    "point a",
    "f: M → N continuous at a: for every ε > 0 there is δ > 0 so that d_M(x,a) < δ ⇒ d_N(f(x),f(a)) < ε. M and N are drawn as separate metric spaces (dims 1/2/3). scrub ε and move a. (Discrete omitted: on a discrete domain every map is continuous.) hausdorff: images of compact seeds with an ε-neighborhood.",
    [
      LegendEntry("M", "domain metric space"),
      LegendEntry("N", "codomain metric space"),
      LegendEntry("f", "map M → N"),
      LegendEntry("δ", "tolerance in M (orange, marked ends)"),
      LegendEntry("ε", "tolerance in N (green, marked ends)"),
    ],
    cont_2d,
    cont_3d,
    cont_4d,
  ),
  Concept(
    "topo_closure",
    "closure & boundary",
    "open / closed",
    "radius",
    "switch open vs closed. two sequences: one → interior limit I (always in the set), one → boundary limit L. open ⇒ L omitted; closed ⇒ L drawn. Euclidean: points. Hausdorff: compact sets in d_H (nested disks/spheres; d_H = |radius gap|). Discrete omitted (every set is clopen).",
    [
      LegendEntry("M", "ambient space (Euclidean) / of compact sets (Hausdorff)"),
      LegendEntry("U / F", "open or closed set"),
      LegendEntry("→ I", "interior sequence (green)"),
      LegendEntry("→ L", "boundary sequence"),
      LegendEntry("L", "boundary limit: drawn only when closed"),
    ],
    closure_2d,
    closure_3d,
    closure_4d,
  ),
]

/// Draw-function source for concept × dimension × metric.
/// Keeps the case_param sentinel so the app can inject the live case at eval
/// time (scrubbing case must not remount / restart the drawing).
pub fn source_for(
  concept: Concept,
  dim: Dimension,
  metric: Metric,
  _case_val: Int,
) -> String {
  case metric {
    Euclidean -> euclid_source(concept, dim)
    Discrete -> topology_metrics.discrete(concept.name, dimension_value(dim))
    Hausdorff -> topology_metrics.hausdorff(concept.name, dimension_value(dim))
  }
}

fn euclid_source(concept: Concept, dim: Dimension) -> String {
  case dim {
    Dim2 -> concept.source_2d
    Dim3 -> concept.source_3d
    Dim4 -> concept.source_4d
  }
}

const case_sentinel = "let case_param = 40"

/// Inject the live case slider into a topology / function-space source.
pub fn with_case(source: String, case_val: Int) -> String {
  string.replace(
    source,
    case_sentinel,
    "let case_param = " <> int.to_string(case_val),
  )
}

/// #(name, source) pairs for seeding (default 2D Euclidean, case 40).
pub fn library_entries() -> List(#(String, String)) {
  list.map(concepts, fn(c) { #(c.name, source_for(c, Dim2, Euclidean, 40)) })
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
        "topo_metric_ball",
        "r-neighborhoods",
        "ε radius",
        "center shift",
        "",
        [],
        ball_2d,
        ball_3d,
        ball_4d,
      )
  }
}

pub fn parse_metric(raw: String) -> Metric {
  case raw {
    "discrete" -> Discrete
    "hausdorff" -> Hausdorff
    _ -> Euclidean
  }
}

pub fn metric_value(metric: Metric) -> String {
  case metric {
    Euclidean -> "euclidean"
    Discrete -> "discrete"
    Hausdorff -> "hausdorff"
  }
}

pub fn metric_label(metric: Metric) -> String {
  case metric {
    Euclidean -> "euclidean"
    Discrete -> "discrete"
    Hausdorff -> "hausdorff"
  }
}

pub fn metric_blurb(metric: Metric) -> String {
  case metric {
    Euclidean -> "d₂ euclidean metric"
    Discrete -> "d(x,y)=0 if x=y else 1"
    Hausdorff -> "d_H on compact regions (ε-neighborhoods of sets)"
  }
}

/// Metrics offered for a concept. Discrete is omitted for connectedness:
/// any singleton is clopen, so |M|≥2 is always disconnected.
pub fn metrics_for(concept: Concept) -> List(Metric) {
  case concept.name {
    "topo_connectedness" -> [Euclidean, Hausdorff]
    // Discrete domain ⇒ every f is continuous (δ ≤ 1 forces x = a).
    "topo_continuity" -> [Euclidean, Hausdorff]
    // Discrete: every set is clopen, so closure is trivial (cl(U) = U).
    "topo_closure" -> [Euclidean, Hausdorff]
    _ -> [Euclidean, Discrete, Hausdorff]
  }
}

pub fn metric_allowed(concept: Concept, metric: Metric) -> Bool {
  list.contains(metrics_for(concept), metric)
}

pub fn clamp_metric(concept: Concept, metric: Metric) -> Metric {
  case metric_allowed(concept, metric) {
    True -> metric
    False -> Euclidean
  }
}

/// Primary shape control: continuous slider, binary switch, or hidden.
pub type ShapeControl {
  Continuous(label: String)
  Binary(off_label: String, on_label: String)
  Hidden
}

/// Which primary control to show for a concept under the current metric.
pub fn shape_control(concept: Concept, metric: Metric) -> ShapeControl {
  case concept.name, metric {
    "topo_connectedness", _ -> Binary("apart", "joined")
    "topo_metric_ball", Discrete -> Binary("ε ≤ 1", "ε > 1")
    // Euclidean / Hausdorff sequences: fixed pictures (no terms / ε scrubbers).
    "topo_limit_point", Euclidean -> Hidden
    "topo_limit_point", Hausdorff -> Hidden
    // Discrete: xₙ → x iff eventually constant — switch converges vs wanders.
    "topo_limit_point", Discrete -> Binary("diverges", "converges")
    // Closure: open vs closed — same approaching sequence; L in or out of the set.
    "topo_closure", _ -> Binary("open", "closed")
    _, _ -> Continuous(concept.slider_label)
  }
}

/// True when the primary control is a binary switch (shape_slider 0 vs 100).
pub fn uses_switch(concept: Concept, metric: Metric) -> Bool {
  case shape_control(concept, metric) {
    Binary(_, _) -> True
    Continuous(_) -> False
    Hidden -> False
  }
}

/// Whether the secondary case slider should appear.
pub fn shows_case_slider(concept: Concept, metric: Metric) -> Bool {
  case concept.name, metric {
    "topo_limit_point", Euclidean -> False
    "topo_limit_point", Discrete -> False
    "topo_limit_point", Hausdorff -> False
    _, _ -> concept.case_label != ""
  }
}

/// Inclusive bounds for the primary shape slider under this concept/metric.
pub fn shape_slider_bounds(concept: Concept, metric: Metric) -> #(Int, Int) {
  case concept.name, metric {
    "topo_open_cover", Discrete -> #(1, 5)
    _, _ -> #(0, 100)
  }
}

pub fn clamp_shape_slider(
  concept: Concept,
  metric: Metric,
  value: Int,
) -> Int {
  let #(lo, hi) = shape_slider_bounds(concept, metric)
  case value < lo {
    True -> lo
    False ->
      case value > hi {
        True -> hi
        False -> value
      }
  }
}

pub fn parse_dimension(raw: String) -> Dimension {
  case raw {
    "3" -> Dim3
    "4" -> Dim4
    _ -> Dim2
  }
}

pub fn dimension_value(dim: Dimension) -> String {
  case dim {
    Dim2 -> "2"
    Dim3 -> "3"
    Dim4 -> "4"
  }
}

pub fn dimension_label(dim: Dimension) -> String {
  case dim {
    Dim2 -> "2d"
    Dim3 -> "3d"
    Dim4 -> "4d"
  }
}

/// Dimension picker label; continuity uses 1d/2d/3d (M and N of that dim).
pub fn dimension_label_for(concept: Concept, dim: Dimension) -> String {
  case concept.name {
    "topo_continuity" ->
      case dim {
        Dim2 -> "1d"
        Dim3 -> "2d"
        Dim4 -> "3d"
      }
    _ -> dimension_label(dim)
  }
}

pub fn dimension_blurb(dim: Dimension) -> String {
  case dim {
    Dim2 -> "viewing M ⊂ ℝ² — scroll to zoom"
    Dim3 -> "viewing M ⊂ ℝ³ — drag to orbit, scroll to zoom"
    Dim4 -> "viewing M ⊂ ℝ⁴ — drag to orbit, scroll to zoom; w−/w+ cubes colored apart"
  }
}

/// Continuity shows separate M and N of dim 1/2/3 (picker still Dim2/3/4).
pub fn dimension_blurb_for(concept: Concept, dim: Dimension) -> String {
  case concept.name {
    "topo_continuity" ->
      case dim {
        Dim2 -> "M, N ⊂ ℝ¹ — scroll to zoom"
        Dim3 -> "M, N ⊂ ℝ² — scroll to zoom"
        Dim4 -> "M, N ⊂ ℝ³ — drag to orbit, scroll to zoom"
      }
    _ -> dimension_blurb(dim)
  }
}

/// Continuity only orbits when showing 3D M and N (picker Dim4).
pub fn continuity_orbits(dim: Dimension) -> Bool {
  case dim {
    Dim4 -> True
    _ -> False
  }
}

const yaw_sentinel = "fn view_yaw() -> Int { 0 }"

const pitch_sentinel = "fn view_pitch() -> Int { 0 }"

const center_x_sentinel = "let center_x = 0"

const center_y_sentinel = "let center_y = 0"

const center_z_sentinel = "let center_z = 0"

const center_w_sentinel = "let center_w = 0"

/// Bake orbit angles into the shared geom helpers (yaw/pitch in degrees).
pub fn with_view(source: String, yaw: Int, pitch: Int) -> String {
  let yk = angle_index(yaw)
  let pk = angle_index(pitch)
  source
  |> string.replace(yaw_sentinel, "fn view_yaw() -> Int { " <> int.to_string(yk) <> " }")
  |> string.replace(
    pitch_sentinel,
    "fn view_pitch() -> Int { " <> int.to_string(pk) <> " }",
  )
}

/// Bake the draggable neighborhood center into r-neighborhood sources.
pub fn with_center(
  source: String,
  cx: Int,
  cy: Int,
  cz: Int,
  cw: Int,
) -> String {
  source
  |> string.replace(center_x_sentinel, "let center_x = " <> int.to_string(cx))
  |> string.replace(center_y_sentinel, "let center_y = " <> int.to_string(cy))
  |> string.replace(center_z_sentinel, "let center_z = " <> int.to_string(cz))
  |> string.replace(center_w_sentinel, "let center_w = " <> int.to_string(cw))
}

/// True when this concept hides the case slider and uses canvas drag instead.
pub fn uses_center_drag(concept: Concept) -> Bool {
  concept.name == "topo_metric_ball"
}

/// Open-cover case scrubber is set-dimension 0…ambient dim (not 0–100).
pub fn uses_set_dimension(concept: Concept) -> Bool {
  concept.name == "topo_open_cover"
}

/// Max dim K for open covers (= ambient dimension).
pub fn cover_dim_max(dim: Dimension) -> Int {
  case dim {
    Dim2 -> 2
    Dim3 -> 3
    Dim4 -> 4
  }
}

pub fn clamp_cover_dim(case_val: Int, dim: Dimension) -> Int {
  let max = cover_dim_max(dim)
  case case_val < 0 {
    True -> 0
    False ->
      case case_val > max {
        True -> max
        False -> case_val
      }
  }
}

/// Half-extent of the ambient frame M for r-neighborhoods (drawing coords).
pub fn space_half(dim: Dimension) -> Int {
  case dim {
    Dim2 -> 420
    Dim3 -> 280
    Dim4 -> 200
  }
}

/// Outer radius of U for the current metric / ε slider (capped to fit in M).
pub fn neighborhood_radius(metric: Metric, dim: Dimension, shape: Int) -> Int {
  case metric {
    Euclidean -> {
      let raw = case dim {
        Dim2 -> 50 + shape * 3
        Dim3 -> 40 + shape * 2
        Dim4 -> 35 + shape * 2
      }
      let half = space_half(dim)
      case raw > half {
        True -> half
        False -> raw
      }
    }
    // Discrete balls are {x} or M — grab radius is just a hit target around x.
    Discrete ->
      case dim {
        Dim2 -> 36
        Dim3 -> 40
        Dim4 -> 40
      }
    Hausdorff -> {
      let outer = case dim {
        Dim2 -> 70 + 18 + shape * 2
        Dim3 -> 55 + 16 + shape
        Dim4 -> 48 + 14 + shape / 2
      }
      let half = space_half(dim)
      case outer > half {
        True -> half
        False -> outer
      }
    }
  }
}

fn clamp_coord(n: Int, lim: Int) -> Int {
  case n < 0 - lim {
    True -> 0 - lim
    False ->
      case n > lim {
        True -> lim
        False -> n
      }
  }
}

/// Lattice size for discrete r-neighborhoods: #(n, step), origin-centered,
/// tiling out to the ambient frame. 3D/4D stay coarse enough for the
/// interpreter's recursion / step limits (n³ / n⁴ points).
pub fn discrete_lattice(dim: Dimension) -> #(Int, Int) {
  case dim {
    // half 420 → ±420; half 280 → ±280; half 200 → ±200
    Dim2 -> #(15, 60)
    Dim3 -> #(5, 140)
    Dim4 -> #(3, 200)
  }
}

fn snap_to_lattice(v: Int, n: Int, step: Int) -> Int {
  let x0 = 0 - { n - 1 } * step / 2
  let half = step / 2
  let raw = case v >= x0 {
    True -> { v - x0 + half } / step
    False -> 0
  }
  let i = case raw > n - 1 {
    True -> n - 1
    False -> raw
  }
  x0 + i * step
}

/// Keep the neighborhood inside M: |cᵢ| + radius ≤ space half-extent per axis.
/// Discrete: snap x onto the finite lattice (hop between points of M).
pub fn clamp_neighborhood_center(
  cx: Int,
  cy: Int,
  cz: Int,
  cw: Int,
  metric: Metric,
  dim: Dimension,
  shape: Int,
) -> #(Int, Int, Int, Int) {
  case metric {
    Discrete -> {
      let #(n, step) = discrete_lattice(dim)
      case dim {
        Dim2 -> #(
          snap_to_lattice(cx, n, step),
          snap_to_lattice(cy, n, step),
          0,
          0,
        )
        Dim3 -> #(
          snap_to_lattice(cx, n, step),
          snap_to_lattice(cy, n, step),
          snap_to_lattice(cz, n, step),
          0,
        )
        Dim4 -> #(
          snap_to_lattice(cx, n, step),
          snap_to_lattice(cy, n, step),
          snap_to_lattice(cz, n, step),
          snap_to_lattice(cw, n, step),
        )
      }
    }
    _ -> {
      let half = space_half(dim)
      let r = neighborhood_radius(metric, dim, shape)
      let lim = case half > r {
        True -> half - r
        False -> 0
      }
      case dim {
        Dim2 -> #(clamp_coord(cx, lim), clamp_coord(cy, lim), 0, 0)
        Dim3 -> #(
          clamp_coord(cx, lim),
          clamp_coord(cy, lim),
          clamp_coord(cz, lim),
          0,
        )
        Dim4 -> #(
          clamp_coord(cx, lim),
          clamp_coord(cy, lim),
          clamp_coord(cz, lim),
          clamp_coord(cw, lim),
        )
      }
    }
  }
}

fn angle_index(degrees: Int) -> Int {
  let d = { degrees % 360 + 360 } % 360
  d * 32 / 360
}

// ── Shared mini-language helpers (appended to each source) ────────────────────

const geom = "
fn circle(c: Point, r: Int, t0: Int, thick: Int) -> List(Path) {
  ring2(c, r, 0, 32, t0, thick)
}

fn ring2(c: Point, r: Int, i: Int, n: Int, t0: Int, thick: Int) -> List(Path) {
  case i >= n {
    True -> []
    False -> {
      let a = Point(c.x + cos_r(r, i, n), c.y + sin_r(r, i, n))
      let b = Point(c.x + cos_r(r, i + 1, n), c.y + sin_r(r, i + 1, n))
      [Path(Line(a, b), t0, t0 + 2, thick), ..ring2(c, r, i + 1, n, t0, thick)]
    }
  }
}

fn cos_r(r: Int, i: Int, n: Int) -> Int {
  r * unit_cos({ i % n } * 32 / n) / 1000
}

fn sin_r(r: Int, i: Int, n: Int) -> Int {
  r * unit_sin({ i % n } * 32 / n) / 1000
}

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

fn view_yaw() -> Int { 0 }

fn view_pitch() -> Int { 0 }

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
  // Orbit in the x–w and y–w planes so the two 3-cubes separate under drag.
  let x1 = { x * cy + w * sy } / 1000
  let w1 = { 0 - x * sy + w * cy } / 1000
  let y1 = { y * cp - w1 * sp } / 1000
  let w2 = { y * sp + w1 * cp } / 1000
  let z1 = z
  Point(x1 + z1 / 2 + w2 / 2, y1 - z1 / 3 - w2 / 2)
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
  let p000 = p3(0 - s, 0 - s, 0 - s)
  let p001 = p3(0 - s, 0 - s, s)
  let p010 = p3(0 - s, s, 0 - s)
  let p011 = p3(0 - s, s, s)
  let p100 = p3(s, 0 - s, 0 - s)
  let p101 = p3(s, 0 - s, s)
  let p110 = p3(s, s, 0 - s)
  let p111 = p3(s, s, s)
  [
    seg(p000, p001, t, 1), seg(p000, p010, t, 1), seg(p000, p100, t, 1),
    seg(p001, p011, t, 1), seg(p001, p101, t, 1),
    seg(p010, p011, t, 1), seg(p010, p110, t, 1),
    seg(p100, p101, t, 1), seg(p100, p110, t, 1),
    seg(p011, p111, t, 1), seg(p101, p111, t, 1), seg(p110, p111, t, 1),
  ]
}

fn tesseract_frame(s: Int, t: Int) -> List(Path) {
  let w0 = 0 - s
  let w1 = s
  list.flatten([
    cube_slice(s, w0, t, 1),
    cube_slice(s, w1, t, 7),
    tesseract_joins(s, w0, w1, t),
    glyph_w_minus(p4(0 - s - 30, 0 - s - 40, 0, w0), 11, t + 2),
    glyph_w_plus(p4(s + 20, 0 - s - 40, 0, w1), 11, t + 2),
  ])
}

fn cube_slice(s: Int, w: Int, t: Int, thick: Int) -> List(Path) {
  let p000 = p4(0 - s, 0 - s, 0 - s, w)
  let p001 = p4(0 - s, 0 - s, s, w)
  let p010 = p4(0 - s, s, 0 - s, w)
  let p011 = p4(0 - s, s, s, w)
  let p100 = p4(s, 0 - s, 0 - s, w)
  let p101 = p4(s, 0 - s, s, w)
  let p110 = p4(s, s, 0 - s, w)
  let p111 = p4(s, s, s, w)
  [
    seg(p000, p001, t, thick), seg(p000, p010, t, thick), seg(p000, p100, t, thick),
    seg(p001, p011, t, thick), seg(p001, p101, t, thick),
    seg(p010, p011, t, thick), seg(p010, p110, t, thick),
    seg(p100, p101, t, thick), seg(p100, p110, t, thick),
    seg(p011, p111, t, thick), seg(p101, p111, t, thick), seg(p110, p111, t, thick),
  ]
}

fn tesseract_joins(s: Int, w0: Int, w1: Int, t: Int) -> List(Path) {
  [
    seg(p4(0 - s, 0 - s, 0 - s, w0), p4(0 - s, 0 - s, 0 - s, w1), t, 5),
    seg(p4(s, 0 - s, 0 - s, w0), p4(s, 0 - s, 0 - s, w1), t, 5),
    seg(p4(0 - s, s, 0 - s, w0), p4(0 - s, s, 0 - s, w1), t, 5),
    seg(p4(s, s, 0 - s, w0), p4(s, s, 0 - s, w1), t, 5),
    seg(p4(0 - s, 0 - s, s, w0), p4(0 - s, 0 - s, s, w1), t, 5),
    seg(p4(s, 0 - s, s, w0), p4(s, 0 - s, s, w1), t, 5),
    seg(p4(0 - s, s, s, w0), p4(0 - s, s, s, w1), t, 5),
    seg(p4(s, s, s, w0), p4(s, s, s, w1), t, 5),
  ]
}

fn glyph_w_minus(p: Point, s: Int, t: Int) -> List(Path) {
  [
    seg(Point(p.x, p.y - s), Point(p.x + s, p.y - s), t, 3),
    seg(Point(p.x, p.y - s), Point(p.x, p.y + s), t, 3),
    seg(Point(p.x, p.y + s), Point(p.x + s, p.y + s), t, 3),
    seg(Point(p.x + s + 6, p.y), Point(p.x + s + 18, p.y), t, 3),
  ]
}

fn glyph_w_plus(p: Point, s: Int, t: Int) -> List(Path) {
  [
    seg(Point(p.x, p.y - s), Point(p.x + s, p.y - s), t, 3),
    seg(Point(p.x, p.y - s), Point(p.x, p.y + s), t, 3),
    seg(Point(p.x, p.y + s), Point(p.x + s, p.y + s), t, 3),
    seg(Point(p.x + s + 6, p.y), Point(p.x + s + 18, p.y), t, 3),
    seg(Point(p.x + s + 12, p.y - 6), Point(p.x + s + 12, p.y + 6), t, 3),
  ]
}

fn sphere3(cx: Int, cy: Int, cz: Int, r: Int, t: Int) -> List(Path) {
  list.flatten([
    circ_xy(cx, cy, cz, r, t),
    circ_xz(cx, cy, cz, r, t),
    circ_yz(cx, cy, cz, r, t),
  ])
}

fn circ_xy(cx: Int, cy: Int, cz: Int, r: Int, t: Int) -> List(Path) {
  ring3(0, cx, cy, cz, r, 0, 16, t)
}

fn circ_xz(cx: Int, cy: Int, cz: Int, r: Int, t: Int) -> List(Path) {
  ring3(1, cx, cy, cz, r, 0, 16, t)
}

fn circ_yz(cx: Int, cy: Int, cz: Int, r: Int, t: Int) -> List(Path) {
  ring3(2, cx, cy, cz, r, 0, 16, t)
}

fn ring3(plane: Int, cx: Int, cy: Int, cz: Int, r: Int, i: Int, n: Int, t: Int) -> List(Path) {
  case i >= n {
    True -> []
    False -> {
      let a = plane_pt(plane, cx, cy, cz, r, i, n)
      let b = plane_pt(plane, cx, cy, cz, r, i + 1, n)
      [seg(a, b, t, 2), ..ring3(plane, cx, cy, cz, r, i + 1, n, t)]
    }
  }
}

fn plane_pt(plane: Int, cx: Int, cy: Int, cz: Int, r: Int, i: Int, n: Int) -> Point {
  let c = cos_r(r, i, n)
  let s = sin_r(r, i, n)
  case plane {
    0 -> p3(cx + c, cy + s, cz)
    1 -> p3(cx + c, cy, cz + s)
    _ -> p3(cx, cy + c, cz + s)
  }
}

fn sphere4(cx: Int, cy: Int, cz: Int, cw: Int, r: Int, t: Int) -> List(Path) {
  list.flatten([
    circ4_xy(cx, cy, cz, cw, r, t),
    circ4_xz(cx, cy, cz, cw, r, t),
    circ4_xw(cx, cy, cz, cw, r, t),
    circ4_yz(cx, cy, cz, cw, r, t),
  ])
}

fn circ4_xy(cx: Int, cy: Int, cz: Int, cw: Int, r: Int, t: Int) -> List(Path) {
  ring4(0, cx, cy, cz, cw, r, 0, 12, t)
}

fn circ4_xz(cx: Int, cy: Int, cz: Int, cw: Int, r: Int, t: Int) -> List(Path) {
  ring4(1, cx, cy, cz, cw, r, 0, 12, t)
}

fn circ4_xw(cx: Int, cy: Int, cz: Int, cw: Int, r: Int, t: Int) -> List(Path) {
  ring4(2, cx, cy, cz, cw, r, 0, 12, t)
}

fn circ4_yz(cx: Int, cy: Int, cz: Int, cw: Int, r: Int, t: Int) -> List(Path) {
  ring4(3, cx, cy, cz, cw, r, 0, 12, t)
}

fn ring4(plane: Int, cx: Int, cy: Int, cz: Int, cw: Int, r: Int, i: Int, n: Int, t: Int) -> List(Path) {
  case i >= n {
    True -> []
    False -> {
      let a = plane4_pt(plane, cx, cy, cz, cw, r, i, n)
      let b = plane4_pt(plane, cx, cy, cz, cw, r, i + 1, n)
      [seg(a, b, t, 2), ..ring4(plane, cx, cy, cz, cw, r, i + 1, n, t)]
    }
  }
}

fn plane4_pt(plane: Int, cx: Int, cy: Int, cz: Int, cw: Int, r: Int, i: Int, n: Int) -> Point {
  let c = cos_r(r, i, n)
  let s = sin_r(r, i, n)
  case plane {
    0 -> p4(cx + c, cy + s, cz, cw)
    1 -> p4(cx + c, cy, cz + s, cw)
    2 -> p4(cx + c, cy, cz, cw + s)
    _ -> p4(cx, cy + c, cz + s, cw)
  }
}

fn glyph_m(p: Point, s: Int, t: Int) -> List(Path) {
  [
    seg(Point(p.x, p.y + s), Point(p.x, p.y - s), t, 3),
    seg(Point(p.x, p.y - s), Point(p.x + s / 2, p.y), t, 3),
    seg(Point(p.x + s / 2, p.y), Point(p.x + s, p.y - s), t, 3),
    seg(Point(p.x + s, p.y - s), Point(p.x + s, p.y + s), t, 3),
  ]
}

fn glyph_u(p: Point, s: Int, t: Int) -> List(Path) {
  [
    seg(Point(p.x, p.y - s), Point(p.x, p.y + s / 2), t, 3),
    seg(Point(p.x, p.y + s / 2), Point(p.x + s / 2, p.y + s), t, 3),
    seg(Point(p.x + s / 2, p.y + s), Point(p.x + s, p.y + s / 2), t, 3),
    seg(Point(p.x + s, p.y + s / 2), Point(p.x + s, p.y - s), t, 3),
  ]
}

fn glyph_v(p: Point, s: Int, t: Int) -> List(Path) {
  [
    seg(Point(p.x, p.y - s), Point(p.x + s / 2, p.y + s), t, 3),
    seg(Point(p.x + s / 2, p.y + s), Point(p.x + s, p.y - s), t, 3),
  ]
}

fn glyph_k(p: Point, s: Int, t: Int) -> List(Path) {
  [
    seg(Point(p.x, p.y - s), Point(p.x, p.y + s), t, 3),
    seg(Point(p.x, p.y), Point(p.x + s, p.y - s), t, 3),
    seg(Point(p.x, p.y), Point(p.x + s, p.y + s), t, 3),
  ]
}

fn glyph_n(p: Point, s: Int, t: Int) -> List(Path) {
  [
    seg(Point(p.x, p.y + s), Point(p.x, p.y - s), t, 3),
    seg(Point(p.x, p.y - s), Point(p.x + s, p.y + s), t, 3),
    seg(Point(p.x + s, p.y + s), Point(p.x + s, p.y - s), t, 3),
  ]
}

fn glyph_x(p: Point, s: Int, t: Int) -> List(Path) {
  [
    seg(Point(p.x - s, p.y - s), Point(p.x + s, p.y + s), t, 4),
    seg(Point(p.x - s, p.y + s), Point(p.x + s, p.y - s), t, 4),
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

fn mark(p: Point, t: Int) -> List(Path) {
  glyph_x(p, 6, t)
}
"

// ── Metric balls ──────────────────────────────────────────────────────────────

// FROZEN: Euclidean r-neighborhoods (2D/3D/4D). Do not edit ball_2d/3d/4d further.
const ball_2d = "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let center_x = 0
  let center_y = 0
  let center_z = 0
  let center_w = 0
  let cx = center_x
  let cy = center_y
  let half = 420
  let r_want = 50 + shape_slider * 3
  let r = case r_want > half {
    True -> half
    False -> r_want
  }
  list.flatten([
    square_frame(half, 0),
    glyph_m(Point(-470, -470), 14, 2),
    circle(Point(cx, cy), r, 6, 2),
    [seg(Point(cx, cy), Point(cx + r, cy), 8, 2)],
    glyph_x(Point(cx, cy), 6, 10),
    glyph_u(Point(cx + r + 48, cy - r - 36), 14, 12),
    glyph_e(Point(cx + r / 2 - 6, cy + 22), 10, 14),
  ])
}
" <> geom

const ball_3d = "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let center_x = 0
  let center_y = 0
  let center_z = 0
  let center_w = 0
  let cx = center_x
  let cy = center_y
  let cz = center_z
  let half = 280
  let r_want = 40 + shape_slider * 2
  let r = case r_want > half {
    True -> half
    False -> r_want
  }
  list.flatten([
    cube_frame(half, 0),
    glyph_m(Point(-420, -360), 14, 2),
    sphere3(cx, cy, cz, r, 8),
    [seg(p3(cx, cy, cz), p3(cx + r, cy, cz), 12, 2)],
    glyph_x(p3(cx, cy, cz), 6, 14),
    glyph_u(p3(cx + r + 55, cy - r - 40, cz), 14, 16),
    glyph_e(p3(cx + r / 2, cy + 24, cz), 10, 18),
  ])
}
" <> geom

const ball_4d = "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let center_x = 0
  let center_y = 0
  let center_z = 0
  let center_w = 0
  let cx = center_x
  let cy = center_y
  let cz = center_z
  let cw = center_w
  let half = 200
  let r_want = 35 + shape_slider * 2
  let r = case r_want > half {
    True -> half
    False -> r_want
  }
  list.flatten([
    tesseract_frame(half, 0),
    glyph_m(Point(-440, -380), 14, 2),
    sphere4(cx, cy, cz, cw, r, 8),
    [seg(p4(cx, cy, cz, cw), p4(cx + r, cy, cz, cw), 12, 2)],
    glyph_x(p4(cx, cy, cz, cw), 6, 14),
    glyph_u(p4(cx + r + 50, cy - r - 36, cz, cw), 14, 16),
    glyph_e(p4(cx + r / 2, cy + 22, cz, cw), 10, 18),
  ])
}
" <> geom

// ── Open covers ───────────────────────────────────────────────────────────────

// FROZEN: Euclidean open covers (2D/3D/4D). Do not edit cover_2d/3d/4d further.
const cover_2d = "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let half = 420
  let k_dim = case_param
  let max_sets = 12
  let sets = 1 + shape_slider * { max_sets - 1 } / 100
  // Leave room so a single cover ball of radius ≈ span still fits in M.
  let span = half * 2 / 3
  list.flatten([
    square_frame(half, 0),
    glyph_m(Point(-470, -470), 14, 2),
    draw_k2(k_dim, span, 2),
    glyph_k(Point(-470, 40), 14, 6),
    cover2(0, sets, k_dim, span, half),
  ])
}

fn draw_k2(k_dim: Int, span: Int, t: Int) -> List(Path) {
  case k_dim {
    0 -> [
      seg(Point(0 - 6, 0 - 6), Point(6, 6), t, 6),
      seg(Point(0 - 6, 6), Point(6, 0 - 6), t, 6),
    ]
    1 -> [
      seg(Point(0 - span, 0), Point(span, 0), t, 6),
      seg(Point(0 - span, -12), Point(0 - span, 12), t, 6),
      seg(Point(span, -12), Point(span, 12), t, 6),
    ]
    _ -> list.flatten([
      circle(Point(0, 0), span, t, 6),
      circle(Point(0, 0), span * 2 / 3, t + 1, 6),
      circle(Point(0, 0), span / 3, t + 2, 6),
      [seg(Point(0 - span, 0), Point(span, 0), t + 3, 6)],
      [seg(Point(0, 0 - span), Point(0, span), t + 4, 6)],
    ])
  }
}

fn abs_i(n: Int) -> Int {
  case n < 0 {
    True -> 0 - n
    False -> n
  }
}

fn max2(a: Int, b: Int) -> Int {
  case a > b {
    True -> a
    False -> b
  }
}

/// Ring radius for disk-K covers: small enough that max-in-M balls still cover K.
fn cover_rho(sets: Int, span: Int) -> Int {
  case sets {
    1 -> 0
    2 -> span * 2 / 5
    _ -> span / 2
  }
}

/// Exactly `sets` centers: point → ring; segment → along K; disk → ring inside K.
fn cover_xy(i: Int, sets: Int, k_dim: Int, span: Int) -> Point {
  case k_dim {
    0 -> {
      let ring = 28 + sets * 2
      let ang = case sets {
        1 -> 0
        _ -> i * 32 / sets
      }
      Point(ring * unit_cos(ang) / 1000, ring * unit_sin(ang) / 1000)
    }
    1 -> {
      let step = 2 * span / sets
      Point(0 - span + i * step + step / 2, 0)
    }
    _ -> {
      let rho = cover_rho(sets, span)
      let ang = case sets {
        1 -> 0
        _ -> i * 32 / sets
      }
      Point(rho * unit_cos(ang) / 1000, rho * unit_sin(ang) / 1000)
    }
  }
}

fn cover_radius(i: Int, sets: Int, k_dim: Int, span: Int, half: Int, c: Point) -> Int {
  let r_want = case k_dim {
    0 -> {
      let ring = 28 + sets * 2
      ring + 36
    }
    1 -> span / sets + 28
    _ -> {
      let rho = cover_rho(sets, span)
      case sets {
        1 -> span + 8
        _ -> span + rho / 2 + 24
      }
    }
  }
  let reach = max2(abs_i(c.x), abs_i(c.y))
  // Hard cap: every Uᵢ stays strictly inside the square frame M.
  let r_max = half - reach - 4
  case r_want > r_max {
    True -> r_max
    False -> r_want
  }
}

fn cover2(i: Int, sets: Int, k_dim: Int, span: Int, half: Int) -> List(Path) {
  case i >= sets {
    True -> []
    False -> {
      let c = cover_xy(i, sets, k_dim, span)
      let r = cover_radius(i, sets, k_dim, span, half, c)
      list.append(
        list.append(circle(c, r, i * 3 + 8, 2), glyph_u(Point(c.x - 4, c.y - r - 22), 10, i * 3 + 10)),
        cover2(i + 1, sets, k_dim, span, half),
      )
    }
  }
}
" <> geom

const cover_3d = "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let half = 260
  let k_dim = case_param
  // Cap at 4 cover balls — denser grids hit the eval step limit in 3D.
  let max_sets = 4
  let sets = 1 + shape_slider * { max_sets - 1 } / 100
  let span = half * 2 / 5
  list.flatten([
    cube_frame(half, 0),
    glyph_m(Point(-420, -360), 14, 2),
    draw_k3(k_dim, span, 2),
    glyph_k(Point(-420, 260), 14, 6),
    glyph_u(Point(-420, 300), 12, 8),
    cover3(0, sets, k_dim, span, half),
  ])
}

fn draw_k3(k_dim: Int, span: Int, t: Int) -> List(Path) {
  case k_dim {
    0 -> [
      seg(p3(0 - 6, 0 - 6, 0), p3(6, 6, 0), t, 6),
      seg(p3(0 - 6, 6, 0), p3(6, 0 - 6, 0), t, 6),
    ]
    1 -> [seg(p3(0 - span, 0, 0), p3(span, 0, 0), t, 6)]
    2 -> [
      seg(p3(0 - span, 0 - span, 0), p3(span, 0 - span, 0), t, 6),
      seg(p3(span, 0 - span, 0), p3(span, span, 0), t, 6),
      seg(p3(span, span, 0), p3(0 - span, span, 0), t, 6),
      seg(p3(0 - span, span, 0), p3(0 - span, 0 - span, 0), t, 6),
    ]
    _ -> k_ball3(0, 0, 0, span, t)
  }
}

/// Violet K ball (thickness 6). Cover balls use light_ball3 (thickness 2).
fn k_ball3(cx: Int, cy: Int, cz: Int, r: Int, t: Int) -> List(Path) {
  list.flatten([
    k_ring3(0, cx, cy, cz, r, 0, 8, t),
    k_ring3(1, cx, cy, cz, r, 0, 8, t),
  ])
}

fn k_ring3(plane: Int, cx: Int, cy: Int, cz: Int, r: Int, i: Int, n: Int, t: Int) -> List(Path) {
  case i >= n {
    True -> []
    False -> {
      let a = plane_pt(plane, cx, cy, cz, r, i, n)
      let b = plane_pt(plane, cx, cy, cz, r, i + 1, n)
      [seg(a, b, t, 6), ..k_ring3(plane, cx, cy, cz, r, i + 1, n, t)]
    }
  }
}

fn light_ball3(cx: Int, cy: Int, cz: Int, r: Int, t: Int) -> List(Path) {
  list.flatten([
    ring3(0, cx, cy, cz, r, 0, 8, t),
    ring3(1, cx, cy, cz, r, 0, 8, t),
  ])
}

fn abs_i(n: Int) -> Int {
  case n < 0 {
    True -> 0 - n
    False -> n
  }
}

fn max2(a: Int, b: Int) -> Int {
  case a > b {
    True -> a
    False -> b
  }
}

fn min2(a: Int, b: Int) -> Int {
  case a < b {
    True -> a
    False -> b
  }
}

fn hyp(a: Int, b: Int) -> Int {
  let aa = abs_i(a)
  let bb = abs_i(b)
  max2(aa, bb) + min2(aa, bb) * 3 / 4
}

/// Disk/ball K: larger ring. Square K: smaller ring so corners fit in M.
fn cover_rho3(sets: Int, span: Int, k_dim: Int) -> Int {
  case k_dim {
    2 ->
      case sets {
        1 -> 0
        2 -> span / 5
        3 -> span / 5
        4 -> span / 5
        _ -> span / 2
      }
    _ ->
      case sets {
        1 -> 0
        2 -> span * 2 / 5
        _ -> span / 2
      }
  }
}

fn cover3_cx(i: Int, sets: Int, k_dim: Int, span: Int) -> Int {
  case k_dim {
    0 -> {
      let ring = 24 + sets * 2
      let ang = case sets {
        1 -> 0
        _ -> i * 32 / sets
      }
      ring * unit_cos(ang) / 1000
    }
    1 -> {
      let step = 2 * span / sets
      0 - span + i * step + step / 2
    }
    _ -> {
      let rho = cover_rho3(sets, span, k_dim)
      let ang = case sets {
        1 -> 0
        _ -> i * 32 / sets
      }
      rho * unit_cos(ang) / 1000
    }
  }
}

fn cover3_cy(i: Int, sets: Int, k_dim: Int, span: Int) -> Int {
  case k_dim {
    0 -> {
      let ring = 24 + sets * 2
      let ang = case sets {
        1 -> 0
        _ -> i * 32 / sets
      }
      ring * unit_sin(ang) / 1000
    }
    1 -> 0
    _ -> {
      let rho = cover_rho3(sets, span, k_dim)
      let ang = case sets {
        1 -> 0
        _ -> i * 32 / sets
      }
      rho * unit_sin(ang) / 1000
    }
  }
}

fn cover3_cz(i: Int, sets: Int, k_dim: Int, span: Int) -> Int {
  case k_dim < 3 {
    True -> 0
    False -> {
      let rho = cover_rho3(sets, span, k_dim)
      case sets {
        1 -> 0
        _ -> rho * unit_cos(i * 32 / sets + 8) / 2000
      }
    }
  }
}

fn cover3_radius(sets: Int, k_dim: Int, span: Int, half: Int, cx: Int, cy: Int, cz: Int) -> Int {
  let r_want = case k_dim {
    0 -> {
      let ring = 24 + sets * 2
      ring + 32
    }
    1 -> span / sets + 28
    2 -> {
      let rho = cover_rho3(sets, span, k_dim)
      case sets {
        1 -> hyp(span, span) + 4
        _ -> hyp(span, span) - rho / 2 + 12
      }
    }
    _ -> {
      let rho = cover_rho3(sets, span, k_dim)
      case sets {
        1 -> span + 12
        _ -> span + rho / 2 + 28
      }
    }
  }
  let reach = max2(max2(abs_i(cx), abs_i(cy)), abs_i(cz))
  let r_max = half - reach - 4
  case r_want > r_max {
    True -> r_max
    False -> r_want
  }
}

fn cover3(i: Int, sets: Int, k_dim: Int, span: Int, half: Int) -> List(Path) {
  case i >= sets {
    True -> []
    False -> {
      let cx = cover3_cx(i, sets, k_dim, span)
      let cy = cover3_cy(i, sets, k_dim, span)
      let cz = cover3_cz(i, sets, k_dim, span)
      let r = cover3_radius(sets, k_dim, span, half, cx, cy, cz)
      list.append(
        light_ball3(cx, cy, cz, r, i * 3 + 10),
        cover3(i + 1, sets, k_dim, span, half),
      )
    }
  }
}
" <> geom

const cover_4d = "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let half = 200
  let k_dim = case_param
  let max_sets = 4
  let sets = 1 + shape_slider * { max_sets - 1 } / 100
  let span = half * 2 / 5
  list.flatten([
    tesseract_frame(half, 0),
    glyph_m(Point(-440, -380), 14, 2),
    draw_k4(k_dim, span, 2),
    glyph_k(Point(-440, 280), 14, 6),
    glyph_u(Point(-440, 320), 12, 8),
    cover4(0, sets, k_dim, span, half),
  ])
}

fn draw_k4(k_dim: Int, span: Int, t: Int) -> List(Path) {
  case k_dim {
    0 -> [
      seg(p4(0 - 6, 0 - 6, 0, 0), p4(6, 6, 0, 0), t, 6),
      seg(p4(0 - 6, 6, 0, 0), p4(6, 0 - 6, 0, 0), t, 6),
    ]
    1 -> [seg(p4(0 - span, 0, 0, 0), p4(span, 0, 0, 0), t, 6)]
    2 -> [
      seg(p4(0 - span, 0 - span, 0, 0), p4(span, 0 - span, 0, 0), t, 6),
      seg(p4(span, 0 - span, 0, 0), p4(span, span, 0, 0), t, 6),
      seg(p4(span, span, 0, 0), p4(0 - span, span, 0, 0), t, 6),
      seg(p4(0 - span, span, 0, 0), p4(0 - span, 0 - span, 0, 0), t, 6),
    ]
    3 -> k_ball4(0, 0, 0, 0, span, t)
    _ -> k_ball4(0, 0, 0, 0, span, t)
  }
}

fn k_ball4(cx: Int, cy: Int, cz: Int, cw: Int, r: Int, t: Int) -> List(Path) {
  list.flatten([
    k_ring4(0, cx, cy, cz, cw, r, 0, 8, t),
    k_ring4(2, cx, cy, cz, cw, r, 0, 8, t),
  ])
}

fn k_ring4(plane: Int, cx: Int, cy: Int, cz: Int, cw: Int, r: Int, i: Int, n: Int, t: Int) -> List(Path) {
  case i >= n {
    True -> []
    False -> {
      let a = plane4_pt(plane, cx, cy, cz, cw, r, i, n)
      let b = plane4_pt(plane, cx, cy, cz, cw, r, i + 1, n)
      [seg(a, b, t, 6), ..k_ring4(plane, cx, cy, cz, cw, r, i + 1, n, t)]
    }
  }
}

fn light_ball4(cx: Int, cy: Int, cz: Int, cw: Int, r: Int, t: Int) -> List(Path) {
  list.flatten([
    ring4(0, cx, cy, cz, cw, r, 0, 8, t),
    ring4(2, cx, cy, cz, cw, r, 0, 8, t),
  ])
}

fn abs_i(n: Int) -> Int {
  case n < 0 {
    True -> 0 - n
    False -> n
  }
}

fn max2(a: Int, b: Int) -> Int {
  case a > b {
    True -> a
    False -> b
  }
}

fn min2(a: Int, b: Int) -> Int {
  case a < b {
    True -> a
    False -> b
  }
}

fn hyp(a: Int, b: Int) -> Int {
  let aa = abs_i(a)
  let bb = abs_i(b)
  max2(aa, bb) + min2(aa, bb) * 3 / 4
}

fn cover_rho4(sets: Int, span: Int, k_dim: Int) -> Int {
  case k_dim {
    2 ->
      case sets {
        1 -> 0
        2 -> span / 5
        3 -> span / 5
        4 -> span / 5
        _ -> span / 2
      }
    _ ->
      case sets {
        1 -> 0
        2 -> span * 2 / 5
        _ -> span / 2
      }
  }
}

fn cover4_cx(i: Int, sets: Int, k_dim: Int, span: Int) -> Int {
  case k_dim {
    0 -> {
      let ring = 22 + sets * 2
      let ang = case sets {
        1 -> 0
        _ -> i * 32 / sets
      }
      ring * unit_cos(ang) / 1000
    }
    1 -> {
      let step = 2 * span / sets
      0 - span + i * step + step / 2
    }
    _ -> {
      let rho = cover_rho4(sets, span, k_dim)
      let ang = case sets {
        1 -> 0
        _ -> i * 32 / sets
      }
      rho * unit_cos(ang) / 1000
    }
  }
}

fn cover4_cy(i: Int, sets: Int, k_dim: Int, span: Int) -> Int {
  case k_dim {
    0 -> {
      let ring = 22 + sets * 2
      let ang = case sets {
        1 -> 0
        _ -> i * 32 / sets
      }
      ring * unit_sin(ang) / 1000
    }
    1 -> 0
    _ -> {
      let rho = cover_rho4(sets, span, k_dim)
      let ang = case sets {
        1 -> 0
        _ -> i * 32 / sets
      }
      rho * unit_sin(ang) / 1000
    }
  }
}

fn cover4_cz(i: Int, sets: Int, k_dim: Int, span: Int) -> Int {
  case k_dim < 3 {
    True -> 0
    False -> {
      let rho = cover_rho4(sets, span, k_dim)
      case sets {
        1 -> 0
        _ -> rho * unit_cos(i * 32 / sets + 8) / 2000
      }
    }
  }
}

fn cover4_cw(i: Int, sets: Int, k_dim: Int, span: Int) -> Int {
  case k_dim < 3 {
    True -> 0
    False -> {
      let rho = cover_rho4(sets, span, k_dim)
      case sets {
        1 -> 0
        _ -> rho * unit_sin(i * 32 / sets + 8) / 2000
      }
    }
  }
}

fn cover4_radius(sets: Int, k_dim: Int, span: Int, half: Int, cx: Int, cy: Int, cz: Int, cw: Int) -> Int {
  let r_want = case k_dim {
    0 -> {
      let ring = 22 + sets * 2
      ring + 30
    }
    1 -> span / sets + 28
    2 -> {
      let rho = cover_rho4(sets, span, k_dim)
      case sets {
        1 -> hyp(span, span) + 4
        _ -> hyp(span, span) - rho / 2 + 12
      }
    }
    _ -> {
      let rho = cover_rho4(sets, span, k_dim)
      case sets {
        1 -> span + 12
        _ -> span + rho / 2 + 28
      }
    }
  }
  let reach = max2(max2(abs_i(cx), abs_i(cy)), max2(abs_i(cz), abs_i(cw)))
  let r_max = half - reach - 4
  case r_want > r_max {
    True -> r_max
    False -> r_want
  }
}

fn cover4(i: Int, sets: Int, k_dim: Int, span: Int, half: Int) -> List(Path) {
  case i >= sets {
    True -> []
    False -> {
      let cx = cover4_cx(i, sets, k_dim, span)
      let cy = cover4_cy(i, sets, k_dim, span)
      let cz = cover4_cz(i, sets, k_dim, span)
      let cw = cover4_cw(i, sets, k_dim, span)
      let r = cover4_radius(sets, k_dim, span, half, cx, cy, cz, cw)
      list.append(
        light_ball4(cx, cy, cz, cw, r, i * 3 + 8),
        cover4(i + 1, sets, k_dim, span, half),
      )
    }
  }
}
" <> geom

// ── Connectedness ─────────────────────────────────────────────────────────────

const conn_2d = "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let joined = shape_slider >= 50
  let rad = 55 + case_param / 2
  // Apart: U ∩ V = ∅. Joined: centers closer than 2·rad so the open disks meet.
  let sep = case joined {
    True -> rad
    False -> 280
  }
  let lx = 0 - sep / 2
  let rx = sep / 2
  list.flatten([
    square_frame(420, 0),
    glyph_m(Point(-470, -470), 14, 2),
    circle(Point(lx, 0), rad, 6, 2),
    glyph_u(Point(lx - 28, 0 - rad - 55), 14, 10),
    circle(Point(rx, 0), rad, 12, 2),
    glyph_v(Point(rx + 10, 0 - rad - 55), 14, 16),
  ])
}
" <> geom

const conn_3d = "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let joined = shape_slider >= 50
  let rad = 48 + case_param / 3
  let sep = case joined {
    True -> rad
    False -> 220
  }
  let lx = 0 - sep / 2
  let rx = sep / 2
  list.flatten([
    cube_frame(280, 0),
    glyph_m(Point(-420, -360), 14, 2),
    sphere3(lx, 0, 0, rad, 6),
    glyph_u(p3(lx - 20, 0 - rad - 50, 0), 14, 10),
    sphere3(rx, 0, 0, rad, 12),
    glyph_v(p3(rx + 10, 0 - rad - 50, 0), 14, 16),
  ])
}
" <> geom

const conn_4d = "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let joined = shape_slider >= 50
  let rad = 40 + case_param / 4
  // Apart: opposite w-slices. Joined: same w-slice and overlapping in xyz.
  let wn = case joined {
    True -> 0
    False -> 0 - 180
  }
  let wp = case joined {
    True -> 0
    False -> 180
  }
  let sep = case joined {
    True -> rad
    False -> 80
  }
  let lx = 0 - sep / 2
  let rx = sep / 2
  list.flatten([
    tesseract_frame(200, 0),
    glyph_m(Point(-440, -380), 14, 2),
    sphere4(lx, 0, 0, wn, rad, 6),
    glyph_u(p4(lx - 18, 0 - rad - 50, 0, wn), 14, 10),
    sphere4(rx, 0, 0, wp, rad, 12),
    glyph_v(p4(rx + 10, 0 - rad - 50, 0, wp), 14, 16),
  ])
}
" <> geom

// ── Limit points ──────────────────────────────────────────────────────────────

const limit_2d = "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let n = 12
  let half = 420
  // Largest nest strictly inside M; x₁ inside that ball (not on ∂).
  // Each next ball radius sits between d(x_k) and d(x_{k−1}) so x_k ∈ U_k
  // and the previous term is left outside.
  let r_max = half - 12
  let cx = 0
  let cy = 0
  // Off-axis start so the sequence changes both x and y while halving toward x.
  let sx = r_max * 2 / 3
  let sy = r_max / 3
  list.flatten([
    square_frame(half, 0),
    glyph_m(Point(0 - half - 50, 0 - half - 50), 14, 2),
    glyph_x(Point(cx, cy), 8, 10),
    seq_halve(1, n, sx, sy, cx, cy, r_max, 14),
    infinity_tail_2d(n, sx, sy, cx, cy),
  ])
}

fn nest_ball(c: Point, r: Int, t0: Int) -> List(Path) {
  // Same 32-segment circle helper as Euclidean r-neighborhoods.
  circle(c, r, t0, 2)
}

fn abs_i(n: Int) -> Int {
  case n < 0 {
    True -> 0 - n
    False -> n
  }
}

fn max2(a: Int, b: Int) -> Int {
  case a > b {
    True -> a
    False -> b
  }
}

fn min2(a: Int, b: Int) -> Int {
  case a < b {
    True -> a
    False -> b
  }
}

fn dist2(px: Int, py: Int, cx: Int, cy: Int) -> Int {
  let dx = abs_i(px - cx)
  let dy = abs_i(py - cy)
  max2(dx, dy) + min2(dx, dy) * 3 / 4
}

fn seq_halve(k: Int, n: Int, px: Int, py: Int, cx: Int, cy: Int, outer_d: Int, t0: Int) -> List(Path) {
  case k > n {
    True -> []
    False -> {
      let nx = { px + cx } / 2
      let ny = { py + cy } / 2
      let d = dist2(px, py, cx, cy)
      // Strictly between d and outer_d ⇒ point inside, previous term outside.
      let r = { d + outer_d } / 2
      list.flatten([
        nest_ball(Point(cx, cy), r, t0 + k * 2),
        mark(Point(px, py), t0 + k * 2 + 1),
        seq_halve(k + 1, n, nx, ny, cx, cy, d, t0),
      ])
    }
  }
}

fn term_at(k: Int, sx: Int, sy: Int, cx: Int, cy: Int) -> Point {
  case k <= 1 {
    True -> Point(sx, sy)
    False -> {
      let p = term_at(k - 1, sx, sy, cx, cy)
      Point({ p.x + cx } / 2, { p.y + cy } / 2)
    }
  }
}

fn infinity_tail_2d(n: Int, sx: Int, sy: Int, cx: Int, cy: Int) -> List(Path) {
  let a = term_at(n + 1, sx, sy, cx, cy)
  let b = term_at(n + 2, sx, sy, cx, cy)
  let c = term_at(n + 3, sx, sy, cx, cy)
  list.flatten([
    ghost_mark(a, 55),
    ghost_mark(b, 57),
    ghost_mark(c, 59),
  ])
}

fn ghost_mark(p: Point, t: Int) -> List(Path) {
  glyph_x(p, 3, t)
}
" <> geom

const limit_3d = "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let n = 6
  let half = 280
  let r_max = half - 12
  let cx = 0
  let cy = 0
  let cz = 0
  // Off-axis start so the sequence changes x, y, and z while halving toward x.
  // Distances kept under r_max so every nest stays inside M.
  let sx = r_max * 2 / 5
  let sy = r_max / 6
  let sz = r_max / 4
  list.flatten([
    cube_frame(half, 0),
    glyph_m(Point(-420, -360), 14, 2),
    glyph_x(p3(cx, cy, cz), 8, 10),
    seq_halve3(1, n, sx, sy, sz, cx, cy, cz, r_max, 14),
    infinity_tail_3d(n, sx, sy, sz, cx, cy, cz),
  ])
}

fn abs_i(n: Int) -> Int {
  case n < 0 {
    True -> 0 - n
    False -> n
  }
}

fn max2(a: Int, b: Int) -> Int {
  case a > b {
    True -> a
    False -> b
  }
}

fn min2(a: Int, b: Int) -> Int {
  case a < b {
    True -> a
    False -> b
  }
}

fn hyp2(a: Int, b: Int) -> Int {
  let aa = abs_i(a)
  let bb = abs_i(b)
  max2(aa, bb) + min2(aa, bb) * 3 / 4
}

fn dist3(px: Int, py: Int, pz: Int, cx: Int, cy: Int, cz: Int) -> Int {
  hyp2(hyp2(px - cx, py - cy), pz - cz)
}

fn seq_halve3(k: Int, n: Int, px: Int, py: Int, pz: Int, cx: Int, cy: Int, cz: Int, outer_d: Int, t0: Int) -> List(Path) {
  case k > n {
    True -> []
    False -> {
      let nx = { px + cx } / 2
      let ny = { py + cy } / 2
      let nz = { pz + cz } / 2
      let d = dist3(px, py, pz, cx, cy, cz)
      let r = { d + outer_d } / 2
      list.flatten([
        sphere3(cx, cy, cz, r, t0 + k * 2),
        mark(p3(px, py, pz), t0 + k * 2 + 1),
        seq_halve3(k + 1, n, nx, ny, nz, cx, cy, cz, d, t0),
      ])
    }
  }
}

fn term_coord3(k: Int, s: Int, c: Int) -> Int {
  case k <= 1 {
    True -> s
    False -> { term_coord3(k - 1, s, c) + c } / 2
  }
}

fn term_at3(k: Int, sx: Int, sy: Int, sz: Int, cx: Int, cy: Int, cz: Int) -> Point {
  p3(term_coord3(k, sx, cx), term_coord3(k, sy, cy), term_coord3(k, sz, cz))
}

fn infinity_tail_3d(n: Int, sx: Int, sy: Int, sz: Int, cx: Int, cy: Int, cz: Int) -> List(Path) {
  let a = term_at3(n + 1, sx, sy, sz, cx, cy, cz)
  let b = term_at3(n + 2, sx, sy, sz, cx, cy, cz)
  let c = term_at3(n + 3, sx, sy, sz, cx, cy, cz)
  list.flatten([
    ghost_mark3(a, 55),
    ghost_mark3(b, 57),
    ghost_mark3(c, 59),
  ])
}

fn ghost_mark3(p: Point, t: Int) -> List(Path) {
  glyph_x(p, 3, t)
}
" <> geom

const limit_4d = "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  // Keep nests light: full sphere4 × many terms blows the eval step budget
  // at some orbit angles.
  let n = 4
  let half = 200
  let r_max = half - 12
  let cx = 0
  let cy = 0
  let cz = 0
  let cw = 0
  // Off-axis start so the sequence changes x, y, z, and w while halving toward x.
  let sx = r_max * 2 / 5
  let sy = r_max / 6
  let sz = r_max / 5
  let sw = r_max / 4
  list.flatten([
    tesseract_frame(half, 0),
    glyph_m(Point(-440, -380), 14, 2),
    glyph_x(p4(cx, cy, cz, cw), 8, 10),
    seq_halve4(1, n, sx, sy, sz, sw, cx, cy, cz, cw, r_max, 14),
    infinity_tail_4d(n, sx, sy, sz, sw, cx, cy, cz, cw),
  ])
}

fn abs_i(n: Int) -> Int {
  case n < 0 {
    True -> 0 - n
    False -> n
  }
}

fn max2(a: Int, b: Int) -> Int {
  case a > b {
    True -> a
    False -> b
  }
}

fn min2(a: Int, b: Int) -> Int {
  case a < b {
    True -> a
    False -> b
  }
}

fn hyp2(a: Int, b: Int) -> Int {
  let aa = abs_i(a)
  let bb = abs_i(b)
  max2(aa, bb) + min2(aa, bb) * 3 / 4
}

fn dist4(px: Int, py: Int, pz: Int, pw: Int, cx: Int, cy: Int, cz: Int, cw: Int) -> Int {
  hyp2(hyp2(hyp2(px - cx, py - cy), pz - cz), pw - cw)
}

/// Lighter 4-sphere for nests: 3 planes × 8 chords (still reads as 4D when orbiting).
fn nest_sphere4(cx: Int, cy: Int, cz: Int, cw: Int, r: Int, t: Int) -> List(Path) {
  list.flatten([
    nest_ring4(0, cx, cy, cz, cw, r, 0, 8, t),
    nest_ring4(2, cx, cy, cz, cw, r, 0, 8, t),
    nest_ring4(3, cx, cy, cz, cw, r, 0, 8, t),
  ])
}

fn nest_ring4(plane: Int, cx: Int, cy: Int, cz: Int, cw: Int, r: Int, i: Int, n: Int, t: Int) -> List(Path) {
  case i >= n {
    True -> []
    False -> {
      let a = nest_plane4(plane, cx, cy, cz, cw, r, i, n)
      let b = nest_plane4(plane, cx, cy, cz, cw, r, i + 1, n)
      [seg(a, b, t, 2), ..nest_ring4(plane, cx, cy, cz, cw, r, i + 1, n, t)]
    }
  }
}

fn nest_plane4(plane: Int, cx: Int, cy: Int, cz: Int, cw: Int, r: Int, i: Int, n: Int) -> Point {
  let c = cos_r(r, i, n)
  let s = sin_r(r, i, n)
  case plane {
    0 -> p4(cx + c, cy + s, cz, cw)
    2 -> p4(cx + c, cy, cz, cw + s)
    _ -> p4(cx, cy + c, cz + s, cw)
  }
}

fn seq_halve4(k: Int, n: Int, px: Int, py: Int, pz: Int, pw: Int, cx: Int, cy: Int, cz: Int, cw: Int, outer_d: Int, t0: Int) -> List(Path) {
  case k > n {
    True -> []
    False -> {
      let nx = { px + cx } / 2
      let ny = { py + cy } / 2
      let nz = { pz + cz } / 2
      let nw = { pw + cw } / 2
      let d = dist4(px, py, pz, pw, cx, cy, cz, cw)
      let r = { d + outer_d } / 2
      list.flatten([
        nest_sphere4(cx, cy, cz, cw, r, t0 + k * 2),
        mark(p4(px, py, pz, pw), t0 + k * 2 + 1),
        seq_halve4(k + 1, n, nx, ny, nz, nw, cx, cy, cz, cw, d, t0),
      ])
    }
  }
}

fn term_coord4(k: Int, s: Int, c: Int) -> Int {
  case k <= 1 {
    True -> s
    False -> { term_coord4(k - 1, s, c) + c } / 2
  }
}

fn term_at4(k: Int, sx: Int, sy: Int, sz: Int, sw: Int, cx: Int, cy: Int, cz: Int, cw: Int) -> Point {
  p4(
    term_coord4(k, sx, cx),
    term_coord4(k, sy, cy),
    term_coord4(k, sz, cz),
    term_coord4(k, sw, cw),
  )
}

fn infinity_tail_4d(n: Int, sx: Int, sy: Int, sz: Int, sw: Int, cx: Int, cy: Int, cz: Int, cw: Int) -> List(Path) {
  let a = term_at4(n + 1, sx, sy, sz, sw, cx, cy, cz, cw)
  let b = term_at4(n + 2, sx, sy, sz, sw, cx, cy, cz, cw)
  list.flatten([
    ghost_mark4(a, 55),
    ghost_mark4(b, 57),
  ])
}

fn ghost_mark4(p: Point, t: Int) -> List(Path) {
  glyph_x(p, 3, t)
}
" <> geom

// ── Continuity ────────────────────────────────────────────────────────────────
// Picker Dim2/3/4 ⇒ M,N of dimension 1/2/3 (two separate metric spaces, no axes).

const cont_2d = "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let eps = 20 + shape_slider / 2
  let a = case_param - 50
  // 1D spaces: M on top, N below. f stretches a little so δ < ε locally.
  let mx0 = 0 - 280
  let mx1 = 280
  let my = 140
  let nx0 = 0 - 280
  let nx1 = 280
  let ny = 0 - 160
  let ax = a * 2
  let fa = a
  let delta = case eps / 2 < 16 {
    True -> 16
    False -> case eps / 2 > 70 {
      True -> 70
      False -> eps / 2
    }
  }
  list.flatten([
    line_space(mx0, mx1, my, 1),
    glyph_m(Point(mx0 - 40, my + 36), 14, 4),
    line_space(nx0, nx1, ny, 7),
    glyph_n(Point(nx0 - 40, ny - 40), 14, 8),
    // δ-nbhd in M (orange) with vertical end markers
    nbhd_1d(ax, my, delta, 20, 2),
    glyph_x(Point(ax, my), 7, 22),
    glyph_delta(Point(ax + delta + 18, my + 32), 10, 24),
    // ε-nbhd in N (green) with vertical end markers
    nbhd_1d(fa, ny, eps, 30, 5),
    mark(Point(fa, ny), 32),
    glyph_e(Point(fa + eps + 18, ny - 36), 10, 34),
    // f: M → N
    [seg(Point(ax, my - 14), Point(fa, ny + 14), 40, 4)],
  ])
}

fn line_space(x0: Int, x1: Int, y: Int, thick: Int) -> List(Path) {
  [
    seg(Point(x0, y), Point(x1, y), 2, thick),
    seg(Point(x0, y - 10), Point(x0, y + 10), 2, thick),
    seg(Point(x1, y - 10), Point(x1, y + 10), 2, thick),
  ]
}

fn nbhd_1d(c: Int, y: Int, r: Int, t: Int, thick: Int) -> List(Path) {
  let h = 22
  [
    seg(Point(c - r, y), Point(c + r, y), t, thick),
    seg(Point(c - r, y - h), Point(c - r, y + h), t, thick),
    seg(Point(c + r, y - h), Point(c + r, y + h), t, thick),
    seg(Point(c - r, y - h), Point(c + r, y - h), t, thick),
  ]
}

fn glyph_delta(p: Point, s: Int, t: Int) -> List(Path) {
  [
    seg(Point(p.x, p.y - s), Point(p.x, p.y + s), t, 3),
    seg(Point(p.x, p.y - s), Point(p.x + s, p.y - s / 2), t, 3),
    seg(Point(p.x + s, p.y - s / 2), Point(p.x, p.y), t, 3),
  ]
}
" <> geom

const cont_3d = "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let eps = 24 + shape_slider / 2
  let a = case_param - 50
  // 2D spaces: M left, N right — separate square frames.
  let mh = 160
  let nh = 160
  let mcx = 0 - 220
  let mcy = 20
  let ncx = 220
  let ncy = 20
  let ax = mcx + a
  let ay = mcy + a / 3
  let fx = ncx + a / 2
  let fy = ncy + a / 4
  let delta = case eps * 2 / 3 < 20 {
    True -> 20
    False -> case eps * 2 / 3 > 70 {
      True -> 70
      False -> eps * 2 / 3
    }
  }
  list.flatten([
    square_at(mcx, mcy, mh, 1),
    glyph_m(Point(mcx - mh - 40, mcy + mh + 20), 14, 4),
    square_at(ncx, ncy, nh, 7),
    glyph_n(Point(ncx + nh + 16, ncy + nh + 20), 14, 8),
    // δ-ball orange + axis ticks
    nbhd_2d(Point(ax, ay), delta, 20, 2),
    glyph_x(Point(ax, ay), 7, 22),
    glyph_delta(Point(ax + delta + 16, ay - delta - 8), 10, 24),
    // ε-ball green + axis ticks
    nbhd_2d(Point(fx, fy), eps, 30, 5),
    mark(Point(fx, fy), 32),
    glyph_e(Point(fx + eps + 16, fy - eps - 8), 10, 34),
    [seg(Point(ax, ay), Point(fx, fy), 40, 4)],
  ])
}

fn square_at(cx: Int, cy: Int, h: Int, thick: Int) -> List(Path) {
  [
    seg(Point(cx - h, cy - h), Point(cx + h, cy - h), 2, thick),
    seg(Point(cx + h, cy - h), Point(cx + h, cy + h), 2, thick),
    seg(Point(cx + h, cy + h), Point(cx - h, cy + h), 2, thick),
    seg(Point(cx - h, cy + h), Point(cx - h, cy - h), 2, thick),
  ]
}

fn nbhd_2d(c: Point, r: Int, t: Int, thick: Int) -> List(Path) {
  let tick = 14
  list.flatten([
    circle(c, r, t, thick),
    [
      seg(Point(c.x - r, c.y - tick), Point(c.x - r, c.y + tick), t, thick),
      seg(Point(c.x + r, c.y - tick), Point(c.x + r, c.y + tick), t, thick),
      seg(Point(c.x - tick, c.y - r), Point(c.x + tick, c.y - r), t, thick),
      seg(Point(c.x - tick, c.y + r), Point(c.x + tick, c.y + r), t, thick),
    ],
  ])
}

fn glyph_delta(p: Point, s: Int, t: Int) -> List(Path) {
  [
    seg(Point(p.x, p.y - s), Point(p.x, p.y + s), t, 3),
    seg(Point(p.x, p.y - s), Point(p.x + s, p.y - s / 2), t, 3),
    seg(Point(p.x + s, p.y - s / 2), Point(p.x, p.y), t, 3),
  ]
}
" <> geom

const cont_4d = "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let eps = 22 + shape_slider / 3
  let a = case_param - 50
  // 3D spaces: M and N as separate cubes with δ / ε balls.
  let ms = 110
  let ns = 110
  let mox = 0 - 200
  let nox = 200
  let ax = mox + a / 2
  let ay = a / 4
  let az = 0 - a / 5
  let fx = nox + a / 3
  let fy = 0 - a / 4
  let fz = a / 6
  let delta = case eps * 2 / 3 < 18 {
    True -> 18
    False -> case eps * 2 / 3 > 55 {
      True -> 55
      False -> eps * 2 / 3
    }
  }
  list.flatten([
    cube_at(mox, 0, 0, ms, 1),
    glyph_m(Point(-420, 300), 14, 4),
    cube_at(nox, 0, 0, ns, 7),
    glyph_n(Point(360, -340), 14, 8),
    // δ-ball with colored diameters (orange)
    nbhd_3d(ax, ay, az, delta, 20, 2),
    glyph_x(p3(ax, ay, az), 7, 22),
    glyph_delta(p3(ax + delta + 18, ay - delta, az), 10, 24),
    // ε-ball with colored diameters (green)
    nbhd_3d(fx, fy, fz, eps, 30, 5),
    mark(p3(fx, fy, fz), 32),
    glyph_e(p3(fx + eps + 18, fy - eps, fz), 10, 34),
    [seg(p3(ax, ay, az), p3(fx, fy, fz), 40, 4)],
  ])
}

fn cube_at(cx: Int, cy: Int, cz: Int, s: Int, thick: Int) -> List(Path) {
  let p000 = p3(cx - s, cy - s, cz - s)
  let p001 = p3(cx - s, cy - s, cz + s)
  let p010 = p3(cx - s, cy + s, cz - s)
  let p011 = p3(cx - s, cy + s, cz + s)
  let p100 = p3(cx + s, cy - s, cz - s)
  let p101 = p3(cx + s, cy - s, cz + s)
  let p110 = p3(cx + s, cy + s, cz - s)
  let p111 = p3(cx + s, cy + s, cz + s)
  [
    seg(p000, p001, 2, thick), seg(p000, p010, 2, thick), seg(p000, p100, 2, thick),
    seg(p001, p011, 2, thick), seg(p001, p101, 2, thick),
    seg(p010, p011, 2, thick), seg(p010, p110, 2, thick),
    seg(p100, p101, 2, thick), seg(p100, p110, 2, thick),
    seg(p011, p111, 2, thick), seg(p101, p111, 2, thick), seg(p110, p111, 2, thick),
  ]
}

fn nbhd_3d(cx: Int, cy: Int, cz: Int, r: Int, t: Int, thick: Int) -> List(Path) {
  list.flatten([
    sphere_thick(cx, cy, cz, r, t, thick),
    [
      seg(p3(cx - r, cy, cz), p3(cx + r, cy, cz), t, thick),
      seg(p3(cx, cy - r, cz), p3(cx, cy + r, cz), t, thick),
      seg(p3(cx, cy, cz - r), p3(cx, cy, cz + r), t, thick),
    ],
  ])
}

fn sphere_thick(cx: Int, cy: Int, cz: Int, r: Int, t: Int, thick: Int) -> List(Path) {
  list.flatten([
    ring3t(0, cx, cy, cz, r, 0, 16, t, thick),
    ring3t(1, cx, cy, cz, r, 0, 16, t, thick),
    ring3t(2, cx, cy, cz, r, 0, 16, t, thick),
  ])
}

fn ring3t(plane: Int, cx: Int, cy: Int, cz: Int, r: Int, i: Int, n: Int, t: Int, thick: Int) -> List(Path) {
  case i >= n {
    True -> []
    False -> {
      let a = plane_pt(plane, cx, cy, cz, r, i, n)
      let b = plane_pt(plane, cx, cy, cz, r, i + 1, n)
      [seg(a, b, t, thick), ..ring3t(plane, cx, cy, cz, r, i + 1, n, t, thick)]
    }
  }
}

fn glyph_delta(p: Point, s: Int, t: Int) -> List(Path) {
  [
    seg(Point(p.x, p.y - s), Point(p.x, p.y + s), t, 3),
    seg(Point(p.x, p.y - s), Point(p.x + s, p.y - s / 2), t, 3),
    seg(Point(p.x + s, p.y - s / 2), Point(p.x, p.y), t, 3),
  ]
}
" <> geom

// ── Closure ───────────────────────────────────────────────────────────────────
// Switch open / closed. Two sequences: → interior I (always in set), → boundary L.
// Open: L omitted (not in U). Closed: L drawn (in F).

const closure_2d = "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let closed = shape_slider >= 50
  let r = 80 + case_param
  // Boundary limit L on ∂; interior limit I well inside.
  let lx = r * 4 / 5
  let ly = r * 3 / 5
  let ix = 0 - r / 4
  let iy = r / 5
  list.flatten([
    square_frame(420, 0),
    glyph_m(Point(-470, -470), 14, 2),
    set_rim(closed, r),
    glyph_u(Point(r + 48, 0 - r - 40), 14, 10),
    // yₙ → L (boundary); L drawn only when closed.
    approach_seq(1, 8, lx / 4, ly / 4, lx, ly, 4, 30),
    bound_limit(closed, Point(lx, ly), 55),
    // xₙ → I (interior); I always in the set.
    approach_seq(1, 8, ix + r / 2, iy - r / 3, ix, iy, 5, 70),
    cross(Point(ix, iy), 9, 90, 5),
  ])
}

fn set_rim(closed: Bool, r: Int) -> List(Path) {
  case closed {
    True -> circle(Point(0, 0), r, 6, 2)
    False -> circle(Point(0, 0), r, 6, 1)
  }
}

fn bound_limit(closed: Bool, p: Point, t: Int) -> List(Path) {
  case closed {
    True -> cross(p, 10, t, 6)
    False -> []
  }
}

fn cross(p: Point, s: Int, t: Int, thick: Int) -> List(Path) {
  [
    seg(Point(p.x - s, p.y - s), Point(p.x + s, p.y + s), t, thick),
    seg(Point(p.x - s, p.y + s), Point(p.x + s, p.y - s), t, thick),
  ]
}

fn approach_seq(k: Int, n: Int, px: Int, py: Int, lx: Int, ly: Int, thick: Int, t0: Int) -> List(Path) {
  case k > n {
    True -> []
    False -> {
      let nx = { px + lx } / 2
      let ny = { py + ly } / 2
      list.flatten([
        cross(Point(px, py), 6, t0 + k, thick),
        approach_seq(k + 1, n, nx, ny, lx, ly, thick, t0),
      ])
    }
  }
}
" <> geom

const closure_3d = "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let closed = shape_slider >= 50
  let r = 70 + case_param / 2
  let lx = r * 4 / 5
  let ly = r * 2 / 5
  let lz = r / 5
  let ix = 0 - r / 4
  let iy = r / 6
  let iz = 0 - r / 8
  list.flatten([
    cube_frame(280, 0),
    glyph_m(Point(-420, -360), 14, 2),
    set_rim3(closed, r),
    glyph_u(p3(r + 50, 0 - r - 30, 0), 14, 8),
    approach_seq3(1, 7, lx / 4, ly / 4, lz / 4, lx, ly, lz, 4, 30),
    bound_limit3(closed, lx, ly, lz, 55),
    approach_seq3(1, 7, ix + r / 3, iy - r / 4, iz + r / 5, ix, iy, iz, 5, 70),
    cross3(ix, iy, iz, 9, 90, 5),
  ])
}

fn set_rim3(closed: Bool, r: Int) -> List(Path) {
  case closed {
    True -> sphere3(0, 0, 0, r, 6)
    False -> sphere_thick(0, 0, 0, r, 6, 1)
  }
}

fn sphere_thick(cx: Int, cy: Int, cz: Int, r: Int, t: Int, thick: Int) -> List(Path) {
  list.flatten([
    ring3t(0, cx, cy, cz, r, 0, 16, t, thick),
    ring3t(1, cx, cy, cz, r, 0, 16, t, thick),
    ring3t(2, cx, cy, cz, r, 0, 16, t, thick),
  ])
}

fn ring3t(plane: Int, cx: Int, cy: Int, cz: Int, r: Int, i: Int, n: Int, t: Int, thick: Int) -> List(Path) {
  case i >= n {
    True -> []
    False -> {
      let a = plane_pt(plane, cx, cy, cz, r, i, n)
      let b = plane_pt(plane, cx, cy, cz, r, i + 1, n)
      [seg(a, b, t, thick), ..ring3t(plane, cx, cy, cz, r, i + 1, n, t, thick)]
    }
  }
}

fn bound_limit3(closed: Bool, x: Int, y: Int, z: Int, t: Int) -> List(Path) {
  case closed {
    True -> cross3(x, y, z, 10, t, 6)
    False -> []
  }
}

fn cross3(x: Int, y: Int, z: Int, s: Int, t: Int, thick: Int) -> List(Path) {
  let p = p3(x, y, z)
  [
    seg(Point(p.x - s, p.y - s), Point(p.x + s, p.y + s), t, thick),
    seg(Point(p.x - s, p.y + s), Point(p.x + s, p.y - s), t, thick),
  ]
}

fn approach_seq3(k: Int, n: Int, px: Int, py: Int, pz: Int, lx: Int, ly: Int, lz: Int, thick: Int, t0: Int) -> List(Path) {
  case k > n {
    True -> []
    False -> {
      let nx = { px + lx } / 2
      let ny = { py + ly } / 2
      let nz = { pz + lz } / 2
      list.flatten([
        cross3(px, py, pz, 6, t0 + k, thick),
        approach_seq3(k + 1, n, nx, ny, nz, lx, ly, lz, thick, t0),
      ])
    }
  }
}
" <> geom

const closure_4d = "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let closed = shape_slider >= 50
  let r = 60 + case_param / 2
  let lx = r * 3 / 4
  let ly = r / 3
  let lz = r / 5
  let lw = r / 6
  let ix = 0 - r / 4
  let iy = r / 6
  let iz = 0 - r / 8
  let iw = r / 10
  list.flatten([
    tesseract_frame(200, 0),
    glyph_m(Point(-440, -380), 14, 2),
    set_rim4(closed, r),
    glyph_u(p4(r + 48, 0 - r - 28, 0, 0), 14, 8),
    approach_seq4(1, 6, lx / 4, ly / 4, lz / 4, lw / 4, lx, ly, lz, lw, 4, 30),
    bound_limit4(closed, lx, ly, lz, lw, 55),
    approach_seq4(1, 6, ix + r / 3, iy - r / 4, iz + r / 5, iw - r / 6, ix, iy, iz, iw, 5, 70),
    cross4(ix, iy, iz, iw, 9, 90, 5),
  ])
}

fn set_rim4(closed: Bool, r: Int) -> List(Path) {
  case closed {
    True -> sphere4(0, 0, 0, 0, r, 6)
    False -> sphere4_thick(0, 0, 0, 0, r, 6, 1)
  }
}

fn sphere4_thick(cx: Int, cy: Int, cz: Int, cw: Int, r: Int, t: Int, thick: Int) -> List(Path) {
  list.flatten([
    ring4t(0, cx, cy, cz, cw, r, 0, 12, t, thick),
    ring4t(1, cx, cy, cz, cw, r, 0, 12, t, thick),
    ring4t(2, cx, cy, cz, cw, r, 0, 12, t, thick),
  ])
}

fn ring4t(plane: Int, cx: Int, cy: Int, cz: Int, cw: Int, r: Int, i: Int, n: Int, t: Int, thick: Int) -> List(Path) {
  case i >= n {
    True -> []
    False -> {
      let a = plane4_pt(plane, cx, cy, cz, cw, r, i, n)
      let b = plane4_pt(plane, cx, cy, cz, cw, r, i + 1, n)
      [seg(a, b, t, thick), ..ring4t(plane, cx, cy, cz, cw, r, i + 1, n, t, thick)]
    }
  }
}

fn bound_limit4(closed: Bool, x: Int, y: Int, z: Int, w: Int, t: Int) -> List(Path) {
  case closed {
    True -> cross4(x, y, z, w, 10, t, 6)
    False -> []
  }
}

fn cross4(x: Int, y: Int, z: Int, w: Int, s: Int, t: Int, thick: Int) -> List(Path) {
  let p = p4(x, y, z, w)
  [
    seg(Point(p.x - s, p.y - s), Point(p.x + s, p.y + s), t, thick),
    seg(Point(p.x - s, p.y + s), Point(p.x + s, p.y - s), t, thick),
  ]
}

fn approach_seq4(k: Int, n: Int, px: Int, py: Int, pz: Int, pw: Int, lx: Int, ly: Int, lz: Int, lw: Int, thick: Int, t0: Int) -> List(Path) {
  case k > n {
    True -> []
    False -> {
      let nx = { px + lx } / 2
      let ny = { py + ly } / 2
      let nz = { pz + lz } / 2
      let nw = { pw + lw } / 2
      list.flatten([
        cross4(px, py, pz, pw, 6, t0 + k, thick),
        approach_seq4(k + 1, n, nx, ny, nz, nw, lx, ly, lz, lw, thick, t0),
      ])
    }
  }
}
" <> geom
