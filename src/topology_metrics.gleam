//// Discrete and Hausdorff metric visualizations for topology concepts.
//// Higher dimensions reuse projected frames from the shared geom helpers.
//// dim_code is "2" | "3" | "4" (avoids importing topology and creating a cycle).

/// Discrete-metric draw source (keeps case_param sentinel for live scrubbing).
pub fn discrete(concept_name: String, dim_code: String) -> String {
  let body = case concept_name {
    "topo_metric_ball" -> discrete_ball(dim_code)
    "topo_open_cover" -> discrete_cover(dim_code)
    // Connectedness is not offered for discrete M (totally disconnected).
    // Continuity is not offered for discrete M (every f is continuous).
    "topo_limit_point" -> discrete_limit(dim_code)
    // Closure / connectedness / continuity are not offered for discrete M.
    _ -> "fn draw(shape_slider: Int) -> List(Path) { [] }\n"
  }
  frame_prefix(dim_code) <> body <> geom
}

/// Hausdorff-metric draw source (keeps case_param sentinel for live scrubbing).
/// Compact sets are drawn as regions of dimension n or n−1 in ambient ℝⁿ
/// (filled disks / squares in 2D, balls or planar disks in 3D/4D) — not as
/// line segments. Balls in this metric are ε-neighborhoods of those sets.
pub fn hausdorff(concept_name: String, dim_code: String) -> String {
  let body = case concept_name {
    "topo_metric_ball" -> hausdorff_ball(dim_code)
    "topo_open_cover" -> hausdorff_cover(dim_code)
    "topo_connectedness" -> hausdorff_conn(dim_code)
    "topo_limit_point" -> hausdorff_limit(dim_code)
    "topo_continuity" -> hausdorff_cont(dim_code)
    _ -> hausdorff_closure(dim_code)
  }
  frame_prefix(dim_code) <> body <> geom
}

fn frame_prefix(dim_code: String) -> String {
  case dim_code {
    "3" -> "fn space_frame() -> List(Path) { cube_frame(280, 0) }\n"
    "4" -> "fn space_frame() -> List(Path) { tesseract_frame(200, 0) }\n"
    _ -> "fn space_frame() -> List(Path) { square_frame(420, 0) }\n"
  }
}

// ── Discrete metric ───────────────────────────────────────────────────────────
// d(x,y) = 0 if x=y else 1. Open balls: B(x,ε) = {x} for ε ≤ 1, and M for ε > 1.
// M is a fixed finite lattice; drag snaps the center between lattice points.

// FROZEN: discrete r-neighborhoods. Do not edit discrete_ball* further.
fn discrete_ball(dim: String) -> String {
  case dim {
    "3" -> discrete_ball_3()
    "4" -> discrete_ball_4()
    _ -> discrete_ball_2()
  }
}

fn discrete_ball_2() -> String {
  "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let center_x = 0
  let center_y = 0
  let center_z = 0
  let center_w = 0
  let half = 420
  let step = 60
  let n = 2 * { half / step } + 1
  let x0 = 0 - { n - 1 } * step / 2
  let y0 = 0 - { n - 1 } * step / 2
  let cx = center_x
  let cy = center_y
  let open_all = shape_slider >= 50
  list.flatten([
    space_frame(),
    glyph_m(Point(-470, -470), 14, 2),
    marks2(x0, y0, 0, n, step, cx, cy, open_all, 1),
    glyph_x(Point(cx, cy), 6, 10),
    glyph_u(Point(cx + 28, cy - 36), 14, 12),
  ])
}

fn marks2(x0: Int, y0: Int, i: Int, n: Int, step: Int, cx: Int, cy: Int, open_all: Bool, t: Int) -> List(Path) {
  case i >= n * n {
    True -> []
    False -> {
      let px = x0 + { i % n } * step
      let py = y0 + { i / n } * step
      let at_x = px == cx && py == cy
      let thick = case open_all || at_x {
        True -> 2
        False -> 1
      }
      list.append(dot(Point(px, py), t, thick), marks2(x0, y0, i + 1, n, step, cx, cy, open_all, t))
    }
  }
}

fn dot(p: Point, t: Int, thick: Int) -> List(Path) {
  let s = 5
  [
    seg(Point(p.x - s, p.y - s), Point(p.x + s, p.y + s), t, thick),
    seg(Point(p.x - s, p.y + s), Point(p.x + s, p.y - s), t, thick),
  ]
}
"
}

fn discrete_ball_3() -> String {
  "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let center_x = 0
  let center_y = 0
  let center_z = 0
  let center_w = 0
  let half = 280
  let step = 140
  let n = 2 * { half / step } + 1
  let x0 = 0 - { n - 1 } * step / 2
  let y0 = 0 - { n - 1 } * step / 2
  let z0 = 0 - { n - 1 } * step / 2
  let cx = center_x
  let cy = center_y
  let cz = center_z
  let open_all = shape_slider >= 50
  list.flatten([
    space_frame(),
    glyph_m(Point(-420, -360), 14, 2),
    marks3(x0, y0, z0, 0, n, step, cx, cy, cz, open_all, 1),
    glyph_x(p3(cx, cy, cz), 6, 10),
    glyph_u(p3(cx + 32, cy - 40, cz), 14, 12),
  ])
}

fn marks3(x0: Int, y0: Int, z0: Int, i: Int, n: Int, step: Int, cx: Int, cy: Int, cz: Int, open_all: Bool, t: Int) -> List(Path) {
  case i >= n * n * n {
    True -> []
    False -> {
      let gx = i % n
      let gy = { i / n } % n
      let gz = i / { n * n }
      let px = x0 + gx * step
      let py = y0 + gy * step
      let pz = z0 + gz * step
      let at_x = px == cx && py == cy && pz == cz
      let thick = case open_all || at_x {
        True -> 2
        False -> 1
      }
      list.append(dot3(p3(px, py, pz), t, thick), marks3(x0, y0, z0, i + 1, n, step, cx, cy, cz, open_all, t))
    }
  }
}

fn dot3(p: Point, t: Int, thick: Int) -> List(Path) {
  let s = 5
  [
    seg(Point(p.x - s, p.y - s), Point(p.x + s, p.y + s), t, thick),
    seg(Point(p.x - s, p.y + s), Point(p.x + s, p.y - s), t, thick),
  ]
}
"
}

fn discrete_ball_4() -> String {
  "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let center_x = 0
  let center_y = 0
  let center_z = 0
  let center_w = 0
  let half = 200
  let step = 200
  let n = 2 * { half / step } + 1
  let x0 = 0 - { n - 1 } * step / 2
  let y0 = 0 - { n - 1 } * step / 2
  let z0 = 0 - { n - 1 } * step / 2
  let w0 = 0 - { n - 1 } * step / 2
  let cx = center_x
  let cy = center_y
  let cz = center_z
  let cw = center_w
  let open_all = shape_slider >= 50
  list.flatten([
    space_frame(),
    glyph_m(Point(-440, -380), 14, 2),
    marks4(x0, y0, z0, w0, 0, n, step, cx, cy, cz, cw, open_all, 1),
    glyph_x(p4(cx, cy, cz, cw), 6, 10),
    glyph_u(p4(cx + 30, cy - 36, cz, cw), 14, 12),
  ])
}

fn marks4(x0: Int, y0: Int, z0: Int, w0: Int, i: Int, n: Int, step: Int, cx: Int, cy: Int, cz: Int, cw: Int, open_all: Bool, t: Int) -> List(Path) {
  case i >= n * n * n * n {
    True -> []
    False -> {
      let gx = i % n
      let gy = { i / n } % n
      let gz = { i / { n * n } } % n
      let gw = i / { n * n * n }
      let px = x0 + gx * step
      let py = y0 + gy * step
      let pz = z0 + gz * step
      let pw = w0 + gw * step
      let at_x = px == cx && py == cy && pz == cz && pw == cw
      let thick = case open_all || at_x {
        True -> 2
        False -> 1
      }
      list.append(dot4(p4(px, py, pz, pw), t, thick), marks4(x0, y0, z0, w0, i + 1, n, step, cx, cy, cz, cw, open_all, t))
    }
  }
}

fn dot4(p: Point, t: Int, thick: Int) -> List(Path) {
  let s = 5
  [
    seg(Point(p.x - s, p.y - s), Point(p.x + s, p.y + s), t, thick),
    seg(Point(p.x - s, p.y + s), Point(p.x + s, p.y - s), t, thick),
  ]
}
"
}

// FROZEN: discrete open covers. Do not edit discrete_cover* further.
fn discrete_cover(dim: String) -> String {
  case dim {
    "3" -> discrete_cover_3()
    "4" -> discrete_cover_4()
    _ -> discrete_cover_2()
  }
}

/// Discrete open covers: partition lattice M into side×side = 1…25 open sets
/// (slider 1…5, squared). ∪Uᵢ = M; colors cycle 5 hues; violet overdraw = K.
fn discrete_cover_2() -> String {
  "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let half = 420
  let step = 60
  let n = 2 * { half / step } + 1
  let x0 = 0 - { n - 1 } * step / 2
  let y0 = 0 - { n - 1 } * step / 2
  let amb = 2
  let k_dim = case case_param > amb {
    True -> amb
    False -> case_param
  }
  let side = clamp_side(shape_slider)
  list.flatten([
    space_frame(),
    glyph_m(Point(-470, -470), 14, 2),
    glyph_k(Point(-400, 40), 16, 6),
    glyph_u(Point(-400, 80), 14, 10),
    cover_lattice2(x0, y0, 0, n, step, k_dim, side, 1),
  ])
}

fn clamp_side(s: Int) -> Int {
  case s < 1 {
    True -> 1
    False -> case s > 5 {
      True -> 5
      False -> s
    }
  }
}

/// Distinct Uᵢ hues (avoid 1=M, 6=K): orange / cyan / pink / green / light-blue.
fn set_thick(i: Int) -> Int {
  case i % 5 {
    0 -> 2
    1 -> 3
    2 -> 4
    3 -> 5
    _ -> 7
  }
}

fn tile_id(gx: Int, gy: Int, n: Int, side: Int) -> Int {
  let bx = gx * side / n
  let by = gy * side / n
  by * side + bx
}

fn in_k2(px: Int, py: Int, k_dim: Int) -> Bool {
  case k_dim {
    0 -> px == 0 && py == 0
    1 -> py == 0
    _ -> True
  }
}

fn cover_lattice2(x0: Int, y0: Int, i: Int, n: Int, step: Int, k_dim: Int, side: Int, t: Int) -> List(Path) {
  case i >= n * n {
    True -> []
    False -> {
      let gx = i % n
      let gy = i / n
      let px = x0 + gx * step
      let py = y0 + gy * step
      let sid = tile_id(gx, gy, n, side)
      let colored = dot(Point(px, py), t, set_thick(sid))
      let mark = case in_k2(px, py, k_dim) {
        True -> list.append(colored, dot(Point(px, py), t + 1, 6))
        False -> colored
      }
      list.append(
        mark,
        cover_lattice2(x0, y0, i + 1, n, step, k_dim, side, t),
      )
    }
  }
}

fn dot(p: Point, t: Int, thick: Int) -> List(Path) {
  let s = 5
  [
    seg(Point(p.x - s, p.y - s), Point(p.x + s, p.y + s), t, thick),
    seg(Point(p.x - s, p.y + s), Point(p.x + s, p.y - s), t, thick),
  ]
}
"
}

fn discrete_cover_3() -> String {
  "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let half = 280
  let step = 140
  let n = 2 * { half / step } + 1
  let x0 = 0 - { n - 1 } * step / 2
  let y0 = 0 - { n - 1 } * step / 2
  let z0 = 0 - { n - 1 } * step / 2
  let amb = 3
  let k_dim = case case_param > amb {
    True -> amb
    False -> case_param
  }
  let side = clamp_side(shape_slider)
  list.flatten([
    space_frame(),
    glyph_m(Point(-420, -360), 14, 2),
    glyph_k(Point(-400, 40), 16, 6),
    glyph_u(Point(-400, 80), 14, 10),
    cover_lattice3(x0, y0, z0, 0, n, step, k_dim, side, 1),
  ])
}

fn clamp_side(s: Int) -> Int {
  case s < 1 {
    True -> 1
    False -> case s > 5 {
      True -> 5
      False -> s
    }
  }
}

fn set_thick(i: Int) -> Int {
  case i % 5 {
    0 -> 2
    1 -> 3
    2 -> 4
    3 -> 5
    _ -> 7
  }
}

fn tile_id(gx: Int, gy: Int, n: Int, side: Int) -> Int {
  let bx = gx * side / n
  let by = gy * side / n
  by * side + bx
}

fn in_k3(px: Int, py: Int, pz: Int, k_dim: Int) -> Bool {
  case k_dim {
    0 -> px == 0 && py == 0 && pz == 0
    1 -> py == 0 && pz == 0
    2 -> pz == 0
    _ -> True
  }
}

fn cover_lattice3(x0: Int, y0: Int, z0: Int, i: Int, n: Int, step: Int, k_dim: Int, side: Int, t: Int) -> List(Path) {
  case i >= n * n * n {
    True -> []
    False -> {
      let gx = i % n
      let gy = { i / n } % n
      let gz = i / { n * n }
      let px = x0 + gx * step
      let py = y0 + gy * step
      let pz = z0 + gz * step
      let sid = case n < side {
        True -> i % { side * side }
        False -> tile_id(gx, gy, n, side)
      }
      let colored = dot3(p3(px, py, pz), t, set_thick(sid))
      let mark = case in_k3(px, py, pz, k_dim) {
        True -> list.append(colored, dot3(p3(px, py, pz), t + 1, 6))
        False -> colored
      }
      list.append(
        mark,
        cover_lattice3(x0, y0, z0, i + 1, n, step, k_dim, side, t),
      )
    }
  }
}

fn dot3(p: Point, t: Int, thick: Int) -> List(Path) {
  let s = 5
  [
    seg(Point(p.x - s, p.y - s), Point(p.x + s, p.y + s), t, thick),
    seg(Point(p.x - s, p.y + s), Point(p.x + s, p.y - s), t, thick),
  ]
}
"
}

fn discrete_cover_4() -> String {
  "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let half = 200
  let step = 200
  let n = 2 * { half / step } + 1
  let x0 = 0 - { n - 1 } * step / 2
  let y0 = 0 - { n - 1 } * step / 2
  let z0 = 0 - { n - 1 } * step / 2
  let w0 = 0 - { n - 1 } * step / 2
  let amb = 4
  let k_dim = case case_param > amb {
    True -> amb
    False -> case_param
  }
  let side = clamp_side(shape_slider)
  list.flatten([
    space_frame(),
    glyph_m(Point(-440, -380), 14, 2),
    glyph_k(Point(-400, 40), 16, 6),
    glyph_u(Point(-400, 80), 14, 10),
    cover_lattice4(x0, y0, z0, w0, 0, n, step, k_dim, side, 1),
  ])
}

fn clamp_side(s: Int) -> Int {
  case s < 1 {
    True -> 1
    False -> case s > 5 {
      True -> 5
      False -> s
    }
  }
}

fn set_thick(i: Int) -> Int {
  case i % 5 {
    0 -> 2
    1 -> 3
    2 -> 4
    3 -> 5
    _ -> 7
  }
}

fn tile_id(gx: Int, gy: Int, n: Int, side: Int) -> Int {
  let bx = gx * side / n
  let by = gy * side / n
  by * side + bx
}

fn in_k4(px: Int, py: Int, pz: Int, pw: Int, k_dim: Int) -> Bool {
  case k_dim {
    0 -> px == 0 && py == 0 && pz == 0 && pw == 0
    1 -> py == 0 && pz == 0 && pw == 0
    2 -> pz == 0 && pw == 0
    3 -> pw == 0
    _ -> True
  }
}

fn cover_lattice4(x0: Int, y0: Int, z0: Int, w0: Int, i: Int, n: Int, step: Int, k_dim: Int, side: Int, t: Int) -> List(Path) {
  case i >= n * n * n * n {
    True -> []
    False -> {
      let gx = i % n
      let gy = { i / n } % n
      let gz = { i / { n * n } } % n
      let gw = i / { n * n * n }
      let px = x0 + gx * step
      let py = y0 + gy * step
      let pz = z0 + gz * step
      let pw = w0 + gw * step
      let sid = case n < side {
        True -> i % { side * side }
        False -> tile_id(gx, gy, n, side)
      }
      let colored = dot4(p4(px, py, pz, pw), t, set_thick(sid))
      let mark = case in_k4(px, py, pz, pw, k_dim) {
        True -> list.append(colored, dot4(p4(px, py, pz, pw), t + 1, 6))
        False -> colored
      }
      list.append(
        mark,
        cover_lattice4(x0, y0, z0, w0, i + 1, n, step, k_dim, side, t),
      )
    }
  }
}

fn dot4(p: Point, t: Int, thick: Int) -> List(Path) {
  let s = 5
  [
    seg(Point(p.x - s, p.y - s), Point(p.x + s, p.y + s), t, thick),
    seg(Point(p.x - s, p.y + s), Point(p.x + s, p.y - s), t, thick),
  ]
}
"
}

fn discrete_limit(dim: String) -> String {
  case dim {
    "3" -> discrete_limit_3()
    "4" -> discrete_limit_4()
    _ -> discrete_limit_2()
  }
}

fn discrete_limit_2() -> String {
  "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let half = 420
  let step = 60
  let n = 2 * { half / step } + 1
  let x0 = 0 - { n - 1 } * step / 2
  let y0 = 0 - { n - 1 } * step / 2
  // Discrete: xₙ → x iff eventually constant. Switch picks converges vs wanders.
  let converges = shape_slider >= 50
  list.flatten([
    space_frame(),
    glyph_m(Point(-470, -470), 14, 2),
    lattice2(x0, y0, 0, n, step, 1),
    seq2(converges, step),
  ])
}

fn lattice2(x0: Int, y0: Int, i: Int, n: Int, step: Int, t: Int) -> List(Path) {
  case i >= n * n {
    True -> []
    False -> {
      let p = Point(x0 + { i % n } * step, y0 + { i / n } * step)
      list.append(dot(p, t, 1), lattice2(x0, y0, i + 1, n, step, t))
    }
  }
}

fn seq2(converges: Bool, step: Int) -> List(Path) {
  case converges {
    True ->
      // Eventually constant: the whole sequence is one lattice point.
      list.flatten([
        mark(Point(0, 0), 20),
        glyph_x(Point(0, 0), 10, 10),
      ])
    False ->
      // Diverges: a finite collection of distinct lattice points.
      list.flatten([
        mark(Point(step * 2, 0), 14),
        mark(Point(0 - step, step), 16),
        mark(Point(step, 0 - step * 2), 18),
        mark(Point(step * 3, step), 20),
        mark(Point(0 - step * 2, 0 - step), 22),
        mark(Point(step * 2, step * 2), 24),
      ])
  }
}

fn dot(p: Point, t: Int, thick: Int) -> List(Path) {
  let s = 5
  [
    seg(Point(p.x - s, p.y - s), Point(p.x + s, p.y + s), t, thick),
    seg(Point(p.x - s, p.y + s), Point(p.x + s, p.y - s), t, thick),
  ]
}
"
}

fn discrete_limit_3() -> String {
  "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let half = 280
  let step = 140
  let n = 2 * { half / step } + 1
  let x0 = 0 - { n - 1 } * step / 2
  let y0 = 0 - { n - 1 } * step / 2
  let z0 = 0 - { n - 1 } * step / 2
  let converges = shape_slider >= 50
  list.flatten([
    space_frame(),
    glyph_m(Point(-420, -360), 14, 2),
    lattice3(x0, y0, z0, 0, n, step, 1),
    seq3(converges, step),
  ])
}

fn lattice3(x0: Int, y0: Int, z0: Int, i: Int, n: Int, step: Int, t: Int) -> List(Path) {
  case i >= n * n * n {
    True -> []
    False -> {
      let gx = i % n
      let gy = { i / n } % n
      let gz = i / { n * n }
      let p = p3(x0 + gx * step, y0 + gy * step, z0 + gz * step)
      list.append(dot3(p, t, 1), lattice3(x0, y0, z0, i + 1, n, step, t))
    }
  }
}

fn seq3(converges: Bool, step: Int) -> List(Path) {
  case converges {
    True ->
      list.flatten([
        mark(p3(0, 0, 0), 20),
        glyph_x(p3(0, 0, 0), 10, 10),
      ])
    False ->
      list.flatten([
        mark(p3(step, 0, 0), 14),
        mark(p3(0, step, 0), 16),
        mark(p3(0, 0, step), 18),
        mark(p3(0 - step, 0, step), 20),
        mark(p3(step, 0 - step, 0), 22),
        mark(p3(0, step, 0 - step), 24),
      ])
  }
}

fn dot3(p: Point, t: Int, thick: Int) -> List(Path) {
  let s = 5
  [
    seg(Point(p.x - s, p.y - s), Point(p.x + s, p.y + s), t, thick),
    seg(Point(p.x - s, p.y + s), Point(p.x + s, p.y - s), t, thick),
  ]
}
"
}

fn discrete_limit_4() -> String {
  "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let half = 200
  let step = 200
  let n = 2 * { half / step } + 1
  let x0 = 0 - { n - 1 } * step / 2
  let y0 = 0 - { n - 1 } * step / 2
  let z0 = 0 - { n - 1 } * step / 2
  let w0 = 0 - { n - 1 } * step / 2
  let converges = shape_slider >= 50
  list.flatten([
    space_frame(),
    glyph_m(Point(-440, -380), 14, 2),
    lattice4(x0, y0, z0, w0, 0, n, step, 1),
    seq4(converges, step),
  ])
}

fn lattice4(x0: Int, y0: Int, z0: Int, w0: Int, i: Int, n: Int, step: Int, t: Int) -> List(Path) {
  case i >= n * n * n * n {
    True -> []
    False -> {
      let gx = i % n
      let gy = { i / n } % n
      let gz = { i / { n * n } } % n
      let gw = i / { n * n * n }
      let p = p4(x0 + gx * step, y0 + gy * step, z0 + gz * step, w0 + gw * step)
      list.append(dot4(p, t, 1), lattice4(x0, y0, z0, w0, i + 1, n, step, t))
    }
  }
}

fn seq4(converges: Bool, step: Int) -> List(Path) {
  case converges {
    True ->
      list.flatten([
        mark(p4(0, 0, 0, 0), 20),
        glyph_x(p4(0, 0, 0, 0), 10, 10),
      ])
    False ->
      list.flatten([
        mark(p4(step, 0, 0, 0), 14),
        mark(p4(0, step, 0, 0), 16),
        mark(p4(0, 0, step, 0), 18),
        mark(p4(0, 0, 0, step), 20),
        mark(p4(0 - step, 0, 0, step), 22),
        mark(p4(0, 0 - step, step, 0), 24),
      ])
  }
}

fn dot4(p: Point, t: Int, thick: Int) -> List(Path) {
  let s = 5
  [
    seg(Point(p.x - s, p.y - s), Point(p.x + s, p.y + s), t, thick),
    seg(Point(p.x - s, p.y + s), Point(p.x + s, p.y - s), t, thick),
  ]
}
"
}

// ── Hausdorff metric ──────────────────────────────────────────────────────────
// Space of compact subsets with
//   d_H(A,B) = max( sup_{a∈A} d(a,B), sup_{b∈B} d(b,A) ).
// An open ball around a compact A is its ε-neighborhood
//   A^ε = { x | d(x,A) < ε }.
// Seed sets are drawn as regions (filled disks / squares / balls), never as
// bare line segments. Dimension picks ambient ℝⁿ and set dimension ≈ n or n−1.

fn hausdorff_ball(dim: String) -> String {
  case dim {
    "3" -> hausdorff_ball_3()
    "4" -> hausdorff_ball_4()
    _ -> hausdorff_ball_2()
  }
}

// FROZEN: Hausdorff r-neighborhoods 2D. Do not edit further.
fn hausdorff_ball_2() -> String {
  "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let center_x = 0
  let center_y = 0
  let center_z = 0
  let center_w = 0
  let half = 420
  let r = 70
  let eps_want = 18 + shape_slider * 2
  let eps_max = half - r
  let eps = case eps_want > eps_max {
    True -> eps_max
    False -> eps_want
  }
  list.flatten([
    space_frame(),
    glyph_m(Point(-470, -470), 14, 2),
    disk_region(Point(center_x, center_y), r, 6, 6),
    glyph_k(Point(center_x - r - 50, center_y - r - 30), 14, 8),
    disk_outline(Point(center_x, center_y), r + eps, 20, 2),
    glyph_u(Point(center_x + r + eps + 36, center_y - r - eps - 20), 14, 40),
  ])
}
"
}

// FROZEN: Hausdorff r-neighborhoods 3D. Do not edit further.
fn hausdorff_ball_3() -> String {
  "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let center_x = 0
  let center_y = 0
  let center_z = 0
  let center_w = 0
  let half = 280
  let r = 55
  let eps_want = 16 + shape_slider
  let eps_max = half - r
  let eps = case eps_want > eps_max {
    True -> eps_max
    False -> eps_want
  }
  list.flatten([
    space_frame(),
    glyph_m(Point(-420, -360), 14, 2),
    ball_region3(center_x, center_y, center_z, r, 6, 6),
    glyph_k(p3(center_x - r - 40, center_y - r - 20, center_z), 14, 8),
    sphere3(center_x, center_y, center_z, r + eps, 20),
    glyph_u(p3(center_x + r + eps + 30, center_y - r - 20, center_z), 14, 40),
  ])
}
"
}

// FROZEN: Hausdorff r-neighborhoods 4D. Do not edit further.
fn hausdorff_ball_4() -> String {
  "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let center_x = 0
  let center_y = 0
  let center_z = 0
  let center_w = 0
  let half = 200
  let r = 48
  let eps_want = 14 + shape_slider / 2
  let eps_max = half - r
  let eps = case eps_want > eps_max {
    True -> eps_max
    False -> eps_want
  }
  list.flatten([
    space_frame(),
    glyph_m(Point(-440, -380), 14, 2),
    ball_region4(center_x, center_y, center_z, center_w, r, 6, 6),
    glyph_k(p4(center_x - r - 40, center_y - r - 24, center_z, center_w), 14, 8),
    sphere4(center_x, center_y, center_z, center_w, r + eps, 20),
    glyph_u(p4(center_x + r + eps + 28, center_y - r - 20, center_z, center_w), 14, 40),
  ])
}
"
}

fn hausdorff_cover(dim: String) -> String {
  case dim {
    "3" -> hausdorff_cover_3()
    "4" -> hausdorff_cover_4()
    _ -> hausdorff_cover_2()
  }
}

// FROZEN: Hausdorff open covers / compactness 2D. Do not edit further.
fn hausdorff_cover_2() -> String {
  "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let half = 420
  let k_dim = case_param
  let max_sets = 9
  let sets = 1 + shape_slider * { max_sets - 1 } / 100
  let span = half * 2 / 3
  list.flatten([
    space_frame(),
    glyph_m(Point(-470, -470), 14, 2),
    draw_hk2(k_dim, span, 2),
    glyph_k(Point(0 - span - 50, 40), 14, 6),
    cover_disks2(0, sets, k_dim, span, half),
  ])
}

fn draw_hk2(k_dim: Int, span: Int, t: Int) -> List(Path) {
  case k_dim {
    0 -> [
      seg(Point(0 - 6, 0 - 6), Point(6, 6), t, 6),
      seg(Point(0 - 6, 6), Point(6, 0 - 6), t, 6),
    ]
    1 -> [seg(Point(0 - span, 0), Point(span, 0), t, 6)]
    _ -> square_region(Point(0, 0), span, t, 6)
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

/// Ring radius for square-K covers: centers stay inward so max-in-M balls cover K.
fn cover_rho(sets: Int, span: Int) -> Int {
  case sets {
    1 -> 0
    2 -> span / 5
    3 -> span / 5
    4 -> span / 5
    5 -> span / 3
    6 -> span / 2
    7 -> span / 2
    8 -> span / 2
    _ -> span * 4 / 7
  }
}

fn cover_cx(i: Int, sets: Int, k_dim: Int, span: Int) -> Int {
  case k_dim {
    0 -> {
      let ring = 28 + sets * 2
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
      let rho = cover_rho(sets, span)
      let ang = case sets {
        1 -> 0
        _ -> i * 32 / sets
      }
      rho * unit_cos(ang) / 1000
    }
  }
}

fn cover_cy(i: Int, sets: Int, k_dim: Int, span: Int) -> Int {
  case k_dim {
    0 -> {
      let ring = 28 + sets * 2
      let ang = case sets {
        1 -> 0
        _ -> i * 32 / sets
      }
      ring * unit_sin(ang) / 1000
    }
    1 -> 0
    _ -> {
      let rho = cover_rho(sets, span)
      let ang = case sets {
        1 -> 0
        _ -> i * 32 / sets
      }
      rho * unit_sin(ang) / 1000
    }
  }
}

fn cover_r(i: Int, sets: Int, k_dim: Int, span: Int, half: Int, cx: Int, cy: Int) -> Int {
  let r_want = case k_dim {
    0 -> {
      let ring = 28 + sets * 2
      ring + 36
    }
    1 -> span / sets + 28
    _ -> {
      let rho = cover_rho(sets, span)
      case sets {
        1 -> hyp(span, span) + 4
        _ -> hyp(span, span) - rho / 2 + 12
      }
    }
  }
  let reach = max2(abs_i(cx), abs_i(cy))
  // Hard cap: every Uᵢ stays strictly inside the square frame M.
  let r_max = half - reach - 4
  case r_want > r_max {
    True -> r_max
    False -> r_want
  }
}

fn cover_disks2(i: Int, sets: Int, k_dim: Int, span: Int, half: Int) -> List(Path) {
  case i >= sets {
    True -> []
    False -> {
      let cx = cover_cx(i, sets, k_dim, span)
      let cy = cover_cy(i, sets, k_dim, span)
      let r = cover_r(i, sets, k_dim, span, half, cx, cy)
      list.append(
        list.append(disk_outline(Point(cx, cy), r, i * 3 + 10, 2), glyph_u(Point(cx + r / 2, cy - r - 14), 10, i * 3 + 12)),
        cover_disks2(i + 1, sets, k_dim, span, half),
      )
    }
  }
}
"
}

// FROZEN: Hausdorff open covers / compactness 3D. Do not edit further.
fn hausdorff_cover_3() -> String {
  "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let half = 280
  let k_dim = case_param
  let max_sets = 4
  let sets = 1 + shape_slider * { max_sets - 1 } / 100
  let span = half * 2 / 5
  list.flatten([
    space_frame(),
    glyph_m(Point(-420, -360), 14, 2),
    draw_hk3(k_dim, span, 2),
    glyph_k(p3(0 - span - 40, 40, 0), 14, 6),
    glyph_u(Point(-420, 300), 12, 8),
    cover_balls3(0, sets, k_dim, span, half),
  ])
}

fn draw_hk3(k_dim: Int, span: Int, t: Int) -> List(Path) {
  case k_dim {
    0 -> [
      seg(p3(0 - 6, 0 - 6, 0), p3(6, 6, 0), t, 6),
      seg(p3(0 - 6, 6, 0), p3(6, 0 - 6, 0), t, 6),
    ]
    1 -> [seg(p3(0 - span, 0, 0), p3(span, 0, 0), t, 6)]
    2 -> disk_region3(0, 0, 0, span, t, 6)
    _ -> k_ball3(0, 0, 0, span, t)
  }
}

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
      let a = plane_pt3(plane, cx, cy, cz, r, i, n)
      let b = plane_pt3(plane, cx, cy, cz, r, i + 1, n)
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

fn cover_rho3(sets: Int, span: Int) -> Int {
  case sets {
    1 -> 0
    2 -> span * 2 / 5
    _ -> span / 2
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
      let rho = cover_rho3(sets, span)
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
      let rho = cover_rho3(sets, span)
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
      let rho = cover_rho3(sets, span)
      case sets {
        1 -> 0
        _ -> rho * unit_cos(i * 32 / sets + 8) / 2000
      }
    }
  }
}

fn cover3_r(sets: Int, k_dim: Int, span: Int, half: Int, cx: Int, cy: Int, cz: Int) -> Int {
  let r_want = case k_dim {
    0 -> {
      let ring = 24 + sets * 2
      ring + 32
    }
    1 -> span / sets + 28
    _ -> {
      let rho = cover_rho3(sets, span)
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

fn cover_balls3(i: Int, sets: Int, k_dim: Int, span: Int, half: Int) -> List(Path) {
  case i >= sets {
    True -> []
    False -> {
      let cx = cover3_cx(i, sets, k_dim, span)
      let cy = cover3_cy(i, sets, k_dim, span)
      let cz = cover3_cz(i, sets, k_dim, span)
      let r = cover3_r(sets, k_dim, span, half, cx, cy, cz)
      list.append(
        light_ball3(cx, cy, cz, r, i * 3 + 10),
        cover_balls3(i + 1, sets, k_dim, span, half),
      )
    }
  }
}
"
}

fn hausdorff_cover_4() -> String {
  "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let half = 200
  let k_dim = case_param
  let max_sets = 4
  let sets = 1 + shape_slider * { max_sets - 1 } / 100
  let span = half * 2 / 5
  list.flatten([
    space_frame(),
    glyph_m(Point(-440, -380), 14, 2),
    draw_hk4(k_dim, span, 2),
    glyph_k(p4(0 - span - 36, 36, 0, 0), 14, 6),
    cover_balls4(0, sets, k_dim, span, half),
  ])
}

fn draw_hk4(k_dim: Int, span: Int, t: Int) -> List(Path) {
  case k_dim {
    0 -> [
      seg(p4(0 - 6, 0 - 6, 0, 0), p4(6, 6, 0, 0), t, 6),
      seg(p4(0 - 6, 6, 0, 0), p4(6, 0 - 6, 0, 0), t, 6),
    ]
    1 -> [seg(p4(0 - span, 0, 0, 0), p4(span, 0, 0, 0), t, 6)]
    // 2-disk in a 4D ambient (xy plane at z=w=0).
    2 -> disk_region4(0, 0, 0, 0, span, t, 6)
    // 3-ball seed in the w=0 hyperplane.
    3 -> ball3_in4(0, 0, 0, 0, span, t, 6)
    // Full 4-ball seed.
    _ -> ball_region4(0, 0, 0, 0, span, t, 6)
  }
}

fn ball3_in4(cx: Int, cy: Int, cz: Int, cw: Int, r: Int, t: Int, thick: Int) -> List(Path) {
  list.flatten([
    ring4xy(cx, cy, cz, cw, r, 0, 12, t, thick),
    ring4xz(cx, cy, cz, cw, r, 0, 12, t, thick),
    ring4yz(cx, cy, cz, cw, r, 0, 10, t, thick),
    ring4xy(cx, cy, cz, cw, r * 2 / 3, 0, 10, t + 1, thick),
    [seg(p4(cx - r, cy, cz, cw), p4(cx + r, cy, cz, cw), t + 2, thick)],
    [seg(p4(cx, cy - r, cz, cw), p4(cx, cy + r, cz, cw), t + 3, thick)],
    [seg(p4(cx, cy, cz - r, cw), p4(cx, cy, cz + r, cw), t + 4, thick)],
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
  case k_dim < 4 {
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

fn cover4_r(sets: Int, k_dim: Int, span: Int, half: Int, cx: Int, cy: Int, cz: Int, cw: Int) -> Int {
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

fn cover_balls4(i: Int, sets: Int, k_dim: Int, span: Int, half: Int) -> List(Path) {
  case i >= sets {
    True -> []
    False -> {
      let cx = cover4_cx(i, sets, k_dim, span)
      let cy = cover4_cy(i, sets, k_dim, span)
      let cz = cover4_cz(i, sets, k_dim, span)
      let cw = cover4_cw(i, sets, k_dim, span)
      let r = cover4_r(sets, k_dim, span, half, cx, cy, cz, cw)
      // Multi-plane 4D neighborhood (not a flat xy disk).
      list.append(
        sphere4(cx, cy, cz, cw, r, i * 3 + 10),
        cover_balls4(i + 1, sets, k_dim, span, half),
      )
    }
  }
}
"
}

fn hausdorff_conn(dim: String) -> String {
  case dim {
    "3" -> hausdorff_conn_3()
    "4" -> hausdorff_conn_4()
    _ -> hausdorff_conn_2()
  }
}

fn hausdorff_conn_2() -> String {
  "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let joined = shape_slider >= 50
  let rad = 55 + case_param / 4
  let sep = case joined {
    True -> rad
    False -> 260
  }
  let lx = 0 - sep / 2
  let rx = sep / 2
  list.flatten([
    space_frame(),
    glyph_m(Point(-470, -470), 14, 2),
    disk_region(Point(lx, 0), rad, 6, 2),
    disk_region(Point(rx, 0), rad, 12, 2),
    glyph_u(Point(lx - 20, 0 - rad - 40), 14, 10),
    glyph_v(Point(rx + 8, 0 - rad - 40), 14, 16),
  ])
}
"
}

fn hausdorff_conn_3() -> String {
  "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let joined = shape_slider >= 50
  let rad = 42 + case_param / 5
  let sep = case joined {
    True -> rad
    False -> 200
  }
  let lx = 0 - sep / 2
  let rx = sep / 2
  list.flatten([
    space_frame(),
    glyph_m(Point(-420, -360), 14, 2),
    ball_region3(lx, 0, 0, rad, 6, 2),
    ball_region3(rx, 0, 0, rad, 12, 2),
    glyph_u(p3(lx - 16, 0 - rad - 36, 0), 14, 10),
    glyph_v(p3(rx + 8, 0 - rad - 36, 0), 14, 16),
  ])
}
"
}

fn hausdorff_conn_4() -> String {
  "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let joined = shape_slider >= 50
  let rad = 34 + case_param / 6
  // Apart: opposite w-slices. Joined: same w and overlapping 4-balls.
  let wn = case joined {
    True -> 0
    False -> 0 - 140
  }
  let wp = case joined {
    True -> 0
    False -> 140
  }
  let sep = case joined {
    True -> rad
    False -> 80
  }
  let lx = 0 - sep / 2
  let rx = sep / 2
  list.flatten([
    space_frame(),
    glyph_m(Point(-440, -380), 14, 2),
    ball_region4(lx, 0, 0, wn, rad, 6, 2),
    ball_region4(rx, 0, 0, wp, rad, 12, 2),
    glyph_u(p4(lx - 14, 0 - rad - 32, 0, wn), 14, 10),
    glyph_v(p4(rx + 8, 0 - rad - 32, 0, wp), 14, 16),
  ])
}
"
}

fn hausdorff_limit(dim: String) -> String {
  case dim {
    "3" -> hausdorff_limit_3()
    "4" -> hausdorff_limit_4()
    _ -> hausdorff_limit_2()
  }
}

fn hausdorff_limit_2() -> String {
  "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let half = 420
  let r_max = half - 12
  // Limit compact K; sequence Aₙ of compact disks with d_H(Aₙ, K) halved each step.
  let lim = r_max / 4
  let excess = r_max - lim
  let n = 6
  list.flatten([
    space_frame(),
    glyph_m(Point(-470, -470), 14, 2),
    disk_region(Point(0, 0), lim, 4, 6),
    glyph_k(Point(0 - lim - 48, 0 - lim - 28), 14, 6),
    set_seq2(1, n, lim, excess, 14),
  ])
}

fn set_seq2(k: Int, n: Int, lim: Int, excess: Int, t0: Int) -> List(Path) {
  case k > n {
    True -> []
    False -> {
      // A_k has radius lim + excess/2^{k−1}; d_H(A_k, K) = excess/2^{k−1}.
      let extra = excess / pow2(k - 1)
      let r = lim + extra
      list.append(
        disk_region(Point(0, 0), r, t0 + k * 2, 2),
        set_seq2(k + 1, n, lim, excess, t0),
      )
    }
  }
}

fn pow2(e: Int) -> Int {
  case e <= 0 {
    True -> 1
    False -> 2 * pow2(e - 1)
  }
}
"
}

fn hausdorff_limit_3() -> String {
  "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let half = 280
  let r_max = half - 12
  let lim = r_max / 4
  let excess = r_max - lim
  let n = 4
  list.flatten([
    space_frame(),
    glyph_m(Point(-420, -360), 14, 2),
    ball_region3(0, 0, 0, lim, 4, 6),
    glyph_k(p3(0 - lim - 40, 0 - lim - 20, 0), 14, 6),
    set_seq3(1, n, lim, excess, 14),
  ])
}

fn set_seq3(k: Int, n: Int, lim: Int, excess: Int, t0: Int) -> List(Path) {
  case k > n {
    True -> []
    False -> {
      let extra = excess / pow2_3(k - 1)
      let r = lim + extra
      // Compact set A_k as a 3-sphere shell (lighter than filled ball_region).
      list.append(
        sphere3(0, 0, 0, r, t0 + k * 2),
        set_seq3(k + 1, n, lim, excess, t0),
      )
    }
  }
}

fn pow2_3(e: Int) -> Int {
  case e <= 0 {
    True -> 1
    False -> 2 * pow2_3(e - 1)
  }
}
"
}

fn hausdorff_limit_4() -> String {
  "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let half = 200
  let r_max = half - 12
  let lim = r_max / 4
  let excess = r_max - lim
  let n = 3
  list.flatten([
    space_frame(),
    glyph_m(Point(-440, -380), 14, 2),
    ball_region4(0, 0, 0, 0, lim, 4, 6),
    glyph_k(p4(0 - lim - 36, 0 - lim - 20, 0, 0), 14, 6),
    set_seq4(1, n, lim, excess, 14),
  ])
}

fn set_seq4(k: Int, n: Int, lim: Int, excess: Int, t0: Int) -> List(Path) {
  case k > n {
    True -> []
    False -> {
      let extra = excess / pow2_4(k - 1)
      let r = lim + extra
      list.append(
        sphere4(0, 0, 0, 0, r, t0 + k * 2),
        set_seq4(k + 1, n, lim, excess, t0),
      )
    }
  }
}

fn pow2_4(e: Int) -> Int {
  case e <= 0 {
    True -> 1
    False -> 2 * pow2_4(e - 1)
  }
}
"
}

fn hausdorff_cont(dim: String) -> String {
  case dim {
    "3" -> hausdorff_cont_3()
    "4" -> hausdorff_cont_4()
    _ -> hausdorff_cont_2()
  }
}

fn hausdorff_cont_2() -> String {
  "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let eps = 18 + shape_slider / 2
  // δ scales with ε so A^δ ⇒ f(A)^ε under a Lipschitz map of sets.
  let delta = case eps / 2 < 12 {
    True -> 12
    False -> case eps / 2 > 60 {
      True -> 60
      False -> eps / 2
    }
  }
  let shift = case_param - 50
  // 1D spaces: compact segments A ⊂ M and f(A) ⊂ N.
  let my = 140
  let ny = 0 - 160
  let ar = 50
  let ac = shift
  let fc = shift / 2
  let fr = 40
  list.flatten([
    line_space(0 - 300, 300, my, 1),
    glyph_m(Point(-340, my + 36), 14, 4),
    line_space(0 - 300, 300, ny, 7),
    glyph_n(Point(-340, ny - 40), 14, 8),
    // A ⊂ M (violet) and δ-nbhd A^δ (orange)
    nbhd_1d(ac, my, ar, 18, 6),
    nbhd_1d(ac, my, ar + delta, 20, 2),
    glyph_u(Point(ac + ar + 16, my + 28), 12, 22),
    glyph_delta(Point(ac + ar + delta + 14, my - 36), 10, 24),
    // f(A) ⊂ N (violet) and ε-nbhd (green)
    nbhd_1d(fc, ny, fr, 30, 6),
    nbhd_1d(fc, ny, fr + eps, 34, 5),
    glyph_v(Point(fc + fr + 16, ny - 36), 12, 36),
    glyph_e(Point(fc + fr + eps + 14, ny + 28), 10, 38),
    [seg(Point(ac, my - 14), Point(fc, ny + 14), 40, 4)],
  ])
}

fn glyph_delta(p: Point, s: Int, t: Int) -> List(Path) {
  [
    seg(Point(p.x, p.y - s), Point(p.x, p.y + s), t, 3),
    seg(Point(p.x, p.y - s), Point(p.x + s, p.y - s / 2), t, 3),
    seg(Point(p.x + s, p.y - s / 2), Point(p.x, p.y), t, 3),
  ]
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
"
}

fn hausdorff_cont_3() -> String {
  "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let eps = 16 + shape_slider / 2
  let delta = case eps * 2 / 3 < 14 {
    True -> 14
    False -> case eps * 2 / 3 > 55 {
      True -> 55
      False -> eps * 2 / 3
    }
  }
  let shift = case_param - 50
  // 2D spaces: M left, N right — A^δ and f(A)^ε.
  let mh = 160
  let mcx = 0 - 220
  let mcy = 20
  let ncx = 220
  let ncy = 20
  let ar = 42
  let ax = mcx + shift / 3
  let ay = mcy
  let fr = 38
  let fx = ncx + shift / 4
  let fy = ncy
  list.flatten([
    square_at(mcx, mcy, mh, 1),
    glyph_m(Point(mcx - mh - 36, mcy + mh + 16), 14, 4),
    square_at(ncx, ncy, mh, 7),
    glyph_n(Point(ncx + mh + 12, ncy + mh + 16), 14, 8),
    disk_region(Point(ax, ay), ar, 18, 6),
    nbhd_2d(Point(ax, ay), ar + delta, 20, 2),
    glyph_u(Point(ax + ar + 14, ay - ar - 8), 12, 22),
    glyph_delta(Point(ax + ar + delta + 12, ay + ar + delta + 8), 10, 24),
    disk_region(Point(fx, fy), fr, 30, 6),
    nbhd_2d(Point(fx, fy), fr + eps, 34, 5),
    glyph_v(Point(fx + fr + 14, fy - fr - 8), 12, 36),
    glyph_e(Point(fx + fr + eps / 2, fy + fr + eps + 14), 10, 38),
    [seg(Point(ax, ay), Point(fx, fy), 40, 4)],
  ])
}

fn glyph_delta(p: Point, s: Int, t: Int) -> List(Path) {
  [
    seg(Point(p.x, p.y - s), Point(p.x, p.y + s), t, 3),
    seg(Point(p.x, p.y - s), Point(p.x + s, p.y - s / 2), t, 3),
    seg(Point(p.x + s, p.y - s / 2), Point(p.x, p.y), t, 3),
  ]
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
"
}

fn hausdorff_cont_4() -> String {
  "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let eps = 14 + shape_slider / 3
  let delta = case eps * 2 / 3 < 12 {
    True -> 12
    False -> case eps * 2 / 3 > 45 {
      True -> 45
      False -> eps * 2 / 3
    }
  }
  let shift = case_param - 50
  // 3D spaces: M and N as cubes; A^δ and f(A)^ε.
  let mox = 0 - 200
  let nox = 200
  let ar = 36
  let ax = mox + shift / 3
  let ay = shift / 5
  let az = 0
  let fr = 32
  let fx = nox + shift / 4
  let fy = 0 - shift / 5
  let fz = 0
  list.flatten([
    cube_at(mox, 0, 0, 110, 1),
    glyph_m(Point(-420, 300), 14, 4),
    cube_at(nox, 0, 0, 110, 7),
    glyph_n(Point(360, -340), 14, 8),
    ball_region3(ax, ay, az, ar, 18, 6),
    sphere3(ax, ay, az, ar + delta, 20),
    [
      seg(p3(ax - { ar + delta }, ay, az), p3(ax + { ar + delta }, ay, az), 22, 2),
      seg(p3(ax, ay - { ar + delta }, az), p3(ax, ay + { ar + delta }, az), 22, 2),
    ],
    glyph_u(p3(ax + ar + 18, ay - ar, az), 12, 24),
    glyph_delta(p3(ax + ar + delta + 14, ay + ar + delta, az), 10, 26),
    ball_region3(fx, fy, fz, fr, 30, 6),
    sphere3(fx, fy, fz, fr + eps, 34),
    [
      seg(p3(fx - { fr + eps }, fy, fz), p3(fx + { fr + eps }, fy, fz), 36, 5),
      seg(p3(fx, fy - { fr + eps }, fz), p3(fx, fy + { fr + eps }, fz), 36, 5),
    ],
    glyph_v(p3(fx + fr + 18, fy - fr, fz), 12, 38),
    glyph_e(p3(fx + fr + eps / 2, fy + fr + eps + 12, fz), 10, 40),
    [seg(p3(ax, ay, az), p3(fx, fy, fz), 42, 4)],
  ])
}

fn glyph_delta(p: Point, s: Int, t: Int) -> List(Path) {
  [
    seg(Point(p.x, p.y - s), Point(p.x, p.y + s), t, 3),
    seg(Point(p.x, p.y - s), Point(p.x + s, p.y - s / 2), t, 3),
    seg(Point(p.x + s, p.y - s / 2), Point(p.x, p.y), t, 3),
  ]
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
"
}

fn hausdorff_closure(dim: String) -> String {
  case dim {
    "3" -> hausdorff_closure_3()
    "4" -> hausdorff_closure_4()
    _ -> hausdorff_closure_2()
  }
}

fn hausdorff_closure_2() -> String {
  // (𝒦(M), d_H): concentric disks. Few spaced terms (linear in radius, not halved).
  "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let closed = shape_slider >= 50
  let lim = 55 + case_param / 4
  let eps = 110
  let bound_r = lim + eps
  list.flatten([
    space_frame(),
    glyph_m(Point(-470, -470), 14, 2),
    disk_region(Point(0, 0), lim, 4, 6),
    glyph_k(Point(0 - lim - 36, 0 - lim - 24), 14, 6),
    rim(closed, bound_r),
    glyph_u(Point(bound_r + 28, 0 - bound_r - 20), 14, 10),
    // Two spaced compact disks in the outer band → L.
    set_seq(1, 2, lim + eps / 2, bound_r, 2, 20),
    bound_limit(closed, bound_r, 50),
    // Two spaced compact disks in the inner band → I.
    set_seq(1, 2, lim + eps / 2, lim, 5, 70),
  ])
}

fn rim(closed: Bool, r: Int) -> List(Path) {
  case closed {
    True -> disk_outline(Point(0, 0), r, 8, 2)
    False -> disk_outline(Point(0, 0), r, 8, 1)
  }
}

fn bound_limit(closed: Bool, r: Int, t: Int) -> List(Path) {
  case closed {
    True -> disk_outline(Point(0, 0), r, t, 6)
    False -> []
  }
}

fn set_seq(k: Int, n: Int, start: Int, target: Int, thick: Int, t0: Int) -> List(Path) {
  case k > n {
    True -> []
    False -> {
      let cur = start + { target - start } * k / { n + 1 }
      list.flatten([
        disk_outline(Point(0, 0), cur, t0 + k * 2, thick),
        set_seq(k + 1, n, start, target, thick, t0),
      ])
    }
  }
}
"
}

fn hausdorff_closure_3() -> String {
  // shell3 takes thickness so orange / green / violet colors work (sphere3 is locked to 2).
  "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let closed = shape_slider >= 50
  let lim = 40 + case_param / 5
  let eps = 85
  let bound_r = lim + eps
  list.flatten([
    space_frame(),
    glyph_m(Point(-420, -360), 14, 2),
    shell3(lim, 4, 6),
    shell3(lim * 2 / 3, 6, 6),
    glyph_k(p3(0 - lim - 36, 0 - lim - 20, 0), 14, 6),
    glyph_u(p3(bound_r + 24, 0 - bound_r - 16, 0), 14, 10),
    set_seq3(1, 2, lim + eps / 2, bound_r, 2, 20),
    bound_limit3(closed, bound_r, 50),
    set_seq3(1, 2, lim + eps / 2, lim, 5, 70),
  ])
}

fn bound_limit3(closed: Bool, r: Int, t: Int) -> List(Path) {
  case closed {
    True -> shell3(r, t, 6)
    False -> []
  }
}

fn set_seq3(k: Int, n: Int, start: Int, target: Int, thick: Int, t0: Int) -> List(Path) {
  case k > n {
    True -> []
    False -> {
      let cur = start + { target - start } * k / { n + 1 }
      list.flatten([
        shell3(cur, t0 + k * 2, thick),
        set_seq3(k + 1, n, start, target, thick, t0),
      ])
    }
  }
}

fn shell3(r: Int, t: Int, thick: Int) -> List(Path) {
  list.flatten([
    ring3t(0, 0, 0, 0, r, 0, 10, t, thick),
    ring3t(1, 0, 0, 0, r, 0, 10, t, thick),
    ring3t(2, 0, 0, 0, r, 0, 10, t, thick),
  ])
}

fn ring3t(pl: Int, cx: Int, cy: Int, cz: Int, r: Int, i: Int, n: Int, t: Int, thick: Int) -> List(Path) {
  case i >= n {
    True -> []
    False -> {
      let a = plane_pt3(pl, cx, cy, cz, r, i, n)
      let b = plane_pt3(pl, cx, cy, cz, r, i + 1, n)
      [seg(a, b, t, thick), ..ring3t(pl, cx, cy, cz, r, i + 1, n, t, thick)]
    }
  }
}
"
}

fn hausdorff_closure_4() -> String {
  // Full 4D compact shells (xy/xz/xw/yz), not flat xy disks.
  "fn draw(shape_slider: Int) -> List(Path) {
  let case_param = 40
  let closed = shape_slider >= 50
  let lim = 32 + case_param / 6
  let eps = 70
  let bound_r = lim + eps
  list.flatten([
    space_frame(),
    glyph_m(Point(-440, -380), 14, 2),
    ball_region4(0, 0, 0, 0, lim, 4, 6),
    glyph_k(p4(0 - lim - 32, 0 - lim - 18, 0, 0), 14, 6),
    rim4(closed, bound_r),
    glyph_u(p4(bound_r + 20, 0 - bound_r - 14, 0, 0), 14, 10),
    set_seq4(1, 2, lim + eps / 2, bound_r, 2, 20),
    bound_limit4(closed, bound_r, 50),
    set_seq4(1, 2, lim + eps / 2, lim, 5, 70),
  ])
}

fn rim4(closed: Bool, r: Int) -> List(Path) {
  case closed {
    True -> shell4(r, 8, 2)
    False -> shell4(r, 8, 1)
  }
}

fn bound_limit4(closed: Bool, r: Int, t: Int) -> List(Path) {
  case closed {
    True -> shell4(r, t, 6)
    False -> []
  }
}

fn set_seq4(k: Int, n: Int, start: Int, target: Int, thick: Int, t0: Int) -> List(Path) {
  case k > n {
    True -> []
    False -> {
      let cur = start + { target - start } * k / { n + 1 }
      list.flatten([
        shell4(cur, t0 + k * 2, thick),
        set_seq4(k + 1, n, start, target, thick, t0),
      ])
    }
  }
}

fn shell4(r: Int, t: Int, thick: Int) -> List(Path) {
  list.flatten([
    ring4xy(0, 0, 0, 0, r, 0, 10, t, thick),
    ring4xz(0, 0, 0, 0, r, 0, 10, t, thick),
    ring4xw(0, 0, 0, 0, r, 0, 10, t, thick),
    ring4yz(0, 0, 0, 0, r, 0, 8, t, thick),
  ])
}
"
}

// Shared geometry / labels (same helpers as topology.gleam geom block).
const geom = "
fn circle(c: Point, r: Int, t0: Int, thick: Int) -> List(Path) {
  ring2(c, r, 0, 24, t0, thick)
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

fn glyph_m(p: Point, s: Int, t: Int) -> List(Path) {
  [
    seg(Point(p.x, p.y + s), Point(p.x, p.y - s), t, 3),
    seg(Point(p.x, p.y - s), Point(p.x + s / 2, p.y), t, 3),
    seg(Point(p.x + s / 2, p.y), Point(p.x + s, p.y - s), t, 3),
    seg(Point(p.x + s, p.y - s), Point(p.x + s, p.y + s), t, 3),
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

fn mark(p: Point, t: Int) -> List(Path) {
  glyph_x(p, 6, t)
}

fn disk_outline(c: Point, r: Int, t: Int, thick: Int) -> List(Path) {
  circle(c, r, t, thick)
}

fn disk_region(c: Point, r: Int, t: Int, thick: Int) -> List(Path) {
  list.flatten([
    circle(c, r, t, thick),
    circle(c, r * 2 / 3, t + 1, thick),
    circle(c, r / 3, t + 2, thick),
    [seg(Point(c.x - r, c.y), Point(c.x + r, c.y), t + 3, thick)],
    [seg(Point(c.x, c.y - r), Point(c.x, c.y + r), t + 4, thick)],
  ])
}

fn square_region(c: Point, s: Int, t: Int, thick: Int) -> List(Path) {
  let a = Point(c.x - s, c.y - s)
  let b = Point(c.x + s, c.y - s)
  let d = Point(c.x + s, c.y + s)
  let e = Point(c.x - s, c.y + s)
  [
    seg(a, b, t, thick), seg(b, d, t, thick), seg(d, e, t, thick), seg(e, a, t, thick),
    seg(Point(c.x - s / 2, c.y - s / 2), Point(c.x + s / 2, c.y - s / 2), t + 1, thick),
    seg(Point(c.x + s / 2, c.y - s / 2), Point(c.x + s / 2, c.y + s / 2), t + 1, thick),
    seg(Point(c.x + s / 2, c.y + s / 2), Point(c.x - s / 2, c.y + s / 2), t + 1, thick),
    seg(Point(c.x - s / 2, c.y + s / 2), Point(c.x - s / 2, c.y - s / 2), t + 1, thick),
    seg(Point(c.x - s, c.y), Point(c.x + s, c.y), t + 2, thick),
    seg(Point(c.x, c.y - s), Point(c.x, c.y + s), t + 2, thick),
  ]
}

fn sphere3(cx: Int, cy: Int, cz: Int, r: Int, t: Int) -> List(Path) {
  list.flatten([
    ring3(0, cx, cy, cz, r, 0, 12, t),
    ring3(1, cx, cy, cz, r, 0, 12, t),
    ring3(2, cx, cy, cz, r, 0, 12, t),
  ])
}

fn ring3(plane: Int, cx: Int, cy: Int, cz: Int, r: Int, i: Int, n: Int, t: Int) -> List(Path) {
  case i >= n {
    True -> []
    False -> {
      let a = plane_pt3(plane, cx, cy, cz, r, i, n)
      let b = plane_pt3(plane, cx, cy, cz, r, i + 1, n)
      [seg(a, b, t, 2), ..ring3(plane, cx, cy, cz, r, i + 1, n, t)]
    }
  }
}

fn plane_pt3(plane: Int, cx: Int, cy: Int, cz: Int, r: Int, i: Int, n: Int) -> Point {
  let c = cos_r(r, i, n)
  let s = sin_r(r, i, n)
  case plane {
    0 -> p3(cx + c, cy + s, cz)
    1 -> p3(cx + c, cy, cz + s)
    _ -> p3(cx, cy + c, cz + s)
  }
}

fn ball_region3(cx: Int, cy: Int, cz: Int, r: Int, t: Int, thick: Int) -> List(Path) {
  list.flatten([
    sphere3(cx, cy, cz, r, t),
    sphere3(cx, cy, cz, r * 2 / 3, t + 1),
    [seg(p3(cx - r, cy, cz), p3(cx + r, cy, cz), t + 2, thick)],
    [seg(p3(cx, cy - r, cz), p3(cx, cy + r, cz), t + 3, thick)],
  ])
}

fn disk_region3(cx: Int, cy: Int, cz: Int, r: Int, t: Int, thick: Int) -> List(Path) {
  list.flatten([
    ring3(0, cx, cy, cz, r, 0, 16, t),
    ring3(0, cx, cy, cz, r * 2 / 3, 0, 12, t + 1),
    [seg(p3(cx - r, cy, cz), p3(cx + r, cy, cz), t + 2, thick)],
    [seg(p3(cx, cy - r, cz), p3(cx, cy + r, cz), t + 3, thick)],
  ])
}

fn sphere4(cx: Int, cy: Int, cz: Int, cw: Int, r: Int, t: Int) -> List(Path) {
  list.flatten([
    ring4xy(cx, cy, cz, cw, r, 0, 12, t, 2),
    ring4xz(cx, cy, cz, cw, r, 0, 12, t, 2),
    ring4xw(cx, cy, cz, cw, r, 0, 12, t, 2),
    ring4yz(cx, cy, cz, cw, r, 0, 12, t, 2),
  ])
}

/// Compact 4-ball seed: concentric multi-plane rings + x/y/w diameters.
fn ball_region4(cx: Int, cy: Int, cz: Int, cw: Int, r: Int, t: Int, thick: Int) -> List(Path) {
  list.flatten([
    ring4xy(cx, cy, cz, cw, r, 0, 12, t, thick),
    ring4xz(cx, cy, cz, cw, r, 0, 12, t, thick),
    ring4xw(cx, cy, cz, cw, r, 0, 12, t, thick),
    ring4yz(cx, cy, cz, cw, r, 0, 10, t, thick),
    ring4xy(cx, cy, cz, cw, r * 2 / 3, 0, 10, t + 1, thick),
    [seg(p4(cx - r, cy, cz, cw), p4(cx + r, cy, cz, cw), t + 2, thick)],
    [seg(p4(cx, cy - r, cz, cw), p4(cx, cy + r, cz, cw), t + 3, thick)],
    [seg(p4(cx, cy, cz, cw - r), p4(cx, cy, cz, cw + r), t + 4, thick)],
  ])
}

fn ring4yz(cx: Int, cy: Int, cz: Int, cw: Int, r: Int, i: Int, n: Int, t: Int, thick: Int) -> List(Path) {
  case i >= n {
    True -> []
    False -> {
      let a = p4(cx, cy + cos_r(r, i, n), cz + sin_r(r, i, n), cw)
      let b = p4(cx, cy + cos_r(r, i + 1, n), cz + sin_r(r, i + 1, n), cw)
      [seg(a, b, t, thick), ..ring4yz(cx, cy, cz, cw, r, i + 1, n, t, thick)]
    }
  }
}

fn ring4xz(cx: Int, cy: Int, cz: Int, cw: Int, r: Int, i: Int, n: Int, t: Int, thick: Int) -> List(Path) {
  case i >= n {
    True -> []
    False -> {
      let a = p4(cx + cos_r(r, i, n), cy, cz + sin_r(r, i, n), cw)
      let b = p4(cx + cos_r(r, i + 1, n), cy, cz + sin_r(r, i + 1, n), cw)
      [seg(a, b, t, thick), ..ring4xz(cx, cy, cz, cw, r, i + 1, n, t, thick)]
    }
  }
}

fn ring4xw(cx: Int, cy: Int, cz: Int, cw: Int, r: Int, i: Int, n: Int, t: Int, thick: Int) -> List(Path) {
  case i >= n {
    True -> []
    False -> {
      let a = p4(cx + cos_r(r, i, n), cy, cz, cw + sin_r(r, i, n))
      let b = p4(cx + cos_r(r, i + 1, n), cy, cz, cw + sin_r(r, i + 1, n))
      [seg(a, b, t, thick), ..ring4xw(cx, cy, cz, cw, r, i + 1, n, t, thick)]
    }
  }
}

fn disk_outline4(cx: Int, cy: Int, cz: Int, cw: Int, r: Int, t: Int, thick: Int) -> List(Path) {
  ring4xy(cx, cy, cz, cw, r, 0, 16, t, thick)
}

fn disk_region4(cx: Int, cy: Int, cz: Int, cw: Int, r: Int, t: Int, thick: Int) -> List(Path) {
  list.flatten([
    ring4xy(cx, cy, cz, cw, r, 0, 16, t, thick),
    ring4xy(cx, cy, cz, cw, r * 2 / 3, 0, 12, t + 1, thick),
    [seg(p4(cx - r, cy, cz, cw), p4(cx + r, cy, cz, cw), t + 2, thick)],
    [seg(p4(cx, cy - r, cz, cw), p4(cx, cy + r, cz, cw), t + 3, thick)],
  ])
}

fn ring4xy(cx: Int, cy: Int, cz: Int, cw: Int, r: Int, i: Int, n: Int, t: Int, thick: Int) -> List(Path) {
  case i >= n {
    True -> []
    False -> {
      let a = p4(cx + cos_r(r, i, n), cy + sin_r(r, i, n), cz, cw)
      let b = p4(cx + cos_r(r, i + 1, n), cy + sin_r(r, i + 1, n), cz, cw)
      [seg(a, b, t, thick), ..ring4xy(cx, cy, cz, cw, r, i + 1, n, t, thick)]
    }
  }
}
"
