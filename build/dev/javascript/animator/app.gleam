//// Animator -- an application for program-generated drawings.

import builtins
import data.{type Drawing, Drawing}
import drawing
import editor
import errors
import gleam/float
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import lustre
import lustre/attribute as attr
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import lustre/element/html
import lustre/event
import parser
import render
import shape.{type Path}
import topology

/// Your app's public address, once you've deployed it in Problem 13, such as
/// "https://your-username.github.io/animator/".
pub const public_url = ""

/// Set to True if you would like your app's URL included in the course gallery.
pub const include_app_in_gallery = False

/// A link to your video from Problem 14, which anyone with the link can watch.
pub const video_url = ""

/// Set to True if you would like your video included in the course gallery.
pub const include_video_in_gallery = False

const stroke_color = "#e8d8b0"

const blank_drawing = "fn draw(shape_slider: Int) -> List(Path) {\n  []\n}\n"

// ── Model ──────────────────────────────────────────────────────────────────────

pub type Model {
  Model(
    // The code in the editor.
    source: String,
    // Whether the code editor is shown.
    code_open: Bool,
    // Shape slider value passed into draw, in [0, 100].
    shape_slider: Int,
    // Playback speed as a multiple of normal (1.0 = normal).
    speed: Float,
    // Whether playback is paused (speed forced to 0 on the canvas).
    paused: Bool,
    // Saved drawings, kept in sync with localStorage.
    library: List(Drawing),
    // Currently selected drawing name in the library dropdown.
    selected: String,
    // Ambient dimension for topology visualizations (2 / 3 / 4).
    topo_dim: topology.Dimension,
    // Metric on M: Euclidean, discrete, or Hausdorff.
    topo_metric: topology.Metric,
    // Secondary case slider for topology examples, in [0, 100].
    topo_case: Int,
    // Draggable center for r-neighborhoods (ambient coords; z/w for 3D/4D).
    topo_center_x: Int,
    topo_center_y: Int,
    topo_center_z: Int,
    topo_center_w: Int,
    // Orbit angles (degrees) for 3D/4D projections.
    topo_yaw: Int,
    topo_pitch: Int,
    // Latest error message to show in the toast, if any.
    error: Option(String),
  )
}

pub type Msg {
  SetCode(String)

  // Layout controls
  ToggleCode

  // Animation controls
  SetShapeSlider(Int)
  SetSpeed(Float)
  Play
  Pause
  Restart
  SelectDrawing(String)
  SelectTopology(String)
  SetTopoDimension(topology.Dimension)
  SetTopoMetric(topology.Metric)
  SetTopoCase(Int)
  TopoOrbit(Float, Float)
  TopoPan(Float, Float, Float, Float)
  /// Absolute ambient center from clicking a discrete lattice point.
  TopoPick(Float, Float, Float, Float)
  TopoZoomIn
  TopoZoomOut
  TopoResetView
  NewDrawing
  DismissError
}

// ── Init ───────────────────────────────────────────────────────────────────────

pub fn init(_flags: Nil) -> #(Model, Effect(Msg)) {
  let library = data.load_library()
  let selected = initial_selected(library)
  let source = case data.find(library, selected) {
    Ok(Drawing(_, source)) -> source
    Error(Nil) -> blank_drawing
  }
  #(
    Model(
      source: source,
      code_open: True,
      shape_slider: 10,
      speed: 1.0,
      paused: False,
      library: library,
      selected: selected,
      topo_dim: topology.Dim2,
      topo_metric: topology.Euclidean,
      topo_case: 40,
      topo_center_x: 0,
      topo_center_y: 0,
      topo_center_z: 0,
      topo_center_w: 0,
      topo_yaw: 20,
      topo_pitch: -12,
      error: None,
    ),
    effect.batch([
      editor.mount(source, SetCode),
      render.mount_view_controls(TopoOrbit, TopoPan, TopoPick),
      effect.from(fn(dispatch) { dispatch(SetCode(source)) }),
    ]),
  )
}

fn initial_selected(library: List(Drawing)) -> String {
  case data.load_selected() {
    Ok(name) ->
      case data.find(library, name) {
        Ok(_) -> name
        Error(Nil) -> first_name(library)
      }
    Error(Nil) -> first_name(library)
  }
}

fn first_name(library: List(Drawing)) -> String {
  case library {
    [Drawing(name, _), ..] -> name
    [] -> "drawing"
  }
}

fn effective_speed(model: Model) -> Float {
  case model.paused {
    True -> 0.0
    False -> model.speed
  }
}

// Parse and evaluate a draw function at the given shape-slider value, returning
// the rendered paths on success, or a human-readable message on failure.
fn run_source(shape_slider: Int, source: String) -> Result(List(Path), String) {
  case parser.parse_program(source, builtins.global_frame()) {
    Error(msg) -> Error(msg)
    Ok(program) ->
      drawing.try_draw(shape_slider, program)
      // Convert Error(EvalError) to Error(String) with a useful error message.
      |> result.map_error(errors.error_message)
  }
}

fn is_extension(name: String) -> Bool {
  topology.is_concept(name)
}

fn with_clamped_center(model: Model) -> Model {
  case is_r_neighborhood(model) {
    False -> model
    True -> {
      let #(cx, cy, cz, cw) =
        topology.clamp_neighborhood_center(
          model.topo_center_x,
          model.topo_center_y,
          model.topo_center_z,
          model.topo_center_w,
          model.topo_metric,
          model.topo_dim,
          model.shape_slider,
        )
      Model(
        ..model,
        topo_center_x: cx,
        topo_center_y: cy,
        topo_center_z: cz,
        topo_center_w: cw,
      )
    }
  }
}

fn paths_to_drawing(model: Model, paths: List(Path)) -> Effect(Msg) {
  let colored = is_extension(model.selected)
  let rendered =
    list.map(paths, fn(path) {
      render.render_path(path, path_color(colored, path))
    })
  effect.from(fn(_dispatch) {
    render.set_drawing(rendered)
  })
}

// Topology drawings encode roles in Path.thickness (Point/Line/Path unchanged):
// 1 frame M / w−, 2 open sets U, 3 labels, 4 marks/centers, 5 paths/bridges,
// 6 compact K, 7 w+ 3-cube in 4D, 8 failure / counterexample.
fn path_color(topo: Bool, path: Path) -> String {
  case topo {
    False -> stroke_color
    True ->
      case float.round(path.thickness) {
        1 -> "#7a8aaa"
        2 -> "#f0a05a"
        3 -> "#6ec8e0"
        4 -> "#ff7a9a"
        5 -> "#9ddb7a"
        6 -> "#d4a0ff"
        7 -> "#8ec8ff"
        8 -> "#ff3b3b"
        _ -> stroke_color
      }
  }
}

fn eval_source(model: Model, source: String) -> String {
  case is_extension(model.selected) {
    True -> {
      let case_val = case topology.find(model.selected) {
        Some(concept) ->
          case topology.uses_set_dimension(concept) {
            True -> topology.clamp_cover_dim(model.topo_case, model.topo_dim)
            False -> model.topo_case
          }
        None -> model.topo_case
      }
      source
      |> topology.with_case(case_val)
      |> topology.with_center(
        model.topo_center_x,
        model.topo_center_y,
        model.topo_center_z,
        model.topo_center_w,
      )
      |> topology.with_view(model.topo_yaw, model.topo_pitch)
    }
    False -> source
  }
}

fn is_r_neighborhood(model: Model) -> Bool {
  case topology.find(model.selected) {
    Some(concept) -> topology.uses_center_drag(concept)
    None -> False
  }
}

fn orbit_enabled(model: Model) -> Bool {
  case topology.find(model.selected) {
    Some(concept) ->
      case concept.name {
        // Continuity: only 3D M,N (picker Dim4) orbits; 1d/2d stay flat.
        "topo_continuity" -> topology.continuity_orbits(model.topo_dim)
        _ ->
          case model.topo_dim {
            topology.Dim2 -> False
            _ -> True
          }
      }
    None -> False
  }
}

fn dim_code(dim: topology.Dimension) -> Int {
  case dim {
    topology.Dim2 -> 2
    topology.Dim3 -> 3
    topology.Dim4 -> 4
  }
}

fn sync_view_controls(model: Model) -> Effect(Msg) {
  let mode = case is_r_neighborhood(model) {
    True ->
      case orbit_enabled(model) {
        True -> "near-pan"
        False -> "pan"
      }
    False ->
      case orbit_enabled(model) {
        True -> "orbit"
        False -> "none"
      }
  }
  let grab_r = case is_r_neighborhood(model) {
    True -> {
      let r =
        topology.neighborhood_radius(
          model.topo_metric,
          model.topo_dim,
          model.shape_slider,
        )
      // Discrete singleton still needs a grab disc.
      case r > 0 {
        True -> r
        False -> 40
      }
    }
    False -> 0
  }
  let #(lat_n, lat_step) = case is_r_neighborhood(model) {
    True ->
      case model.topo_metric {
        topology.Discrete -> topology.discrete_lattice(model.topo_dim)
        _ -> #(0, 0)
      }
    False -> #(0, 0)
  }
  effect.from(fn(_dispatch) {
    render.set_zoom_enabled(True)
    render.set_drag_mode(mode)
    render.set_pan_hit(
      model.topo_center_x,
      model.topo_center_y,
      model.topo_center_z,
      model.topo_center_w,
      grab_r,
      dim_code(model.topo_dim),
      model.topo_yaw,
      model.topo_pitch,
    )
    render.set_lattice_pick(
      lat_n,
      lat_step,
      dim_code(model.topo_dim),
      model.topo_yaw,
      model.topo_pitch,
    )
  })
}

fn clamp_int(n: Int, lo: Int, hi: Int) -> Int {
  case n < lo {
    True -> lo
    False ->
      case n > hi {
        True -> hi
        False -> n
      }
  }
}

fn apply_speed(rate: Float) -> Effect(Msg) {
  effect.from(fn(_dispatch) { render.set_speed(rate) })
}

fn restart_effect() -> Effect(Msg) {
  effect.from(fn(_dispatch) { render.reset_clock() })
}

fn persist_library(library: List(Drawing), selected: String) -> Effect(Msg) {
  effect.from(fn(_dispatch) {
    data.save_library(library)
    data.save_selected(selected)
  })
}

fn load_drawing(model: Model, name: String, source: String) -> #(Model, Effect(Msg)) {
  // Opening a drawing starts playback; ↻ alone leaves it paused until ▶.
  let #(next, draw_effect) =
    refresh(Model(..model, selected: name, paused: False), source, True)
  #(
    next,
    effect.batch([
      editor.mount(source, SetCode),
      persist_library(next.library, name),
      draw_effect,
      apply_speed(effective_speed(next)),
    ]),
  )
}

fn load_topology(
  model: Model,
  concept: topology.Concept,
  dim: topology.Dimension,
  metric: topology.Metric,
  case_val: Int,
) -> #(Model, Effect(Msg)) {
  let case_val = case topology.uses_set_dimension(concept) {
    True -> topology.clamp_cover_dim(case_val, dim)
    False -> case_val
  }
  let metric = topology.clamp_metric(concept, metric)
  let shape = topology.clamp_shape_slider(concept, metric, model.shape_slider)
  let source = topology.source_for(concept, dim, metric, case_val)
  let library = data.upsert(model.library, concept.name, source)
  load_drawing(
    Model(
      ..model,
      library: library,
      shape_slider: shape,
      topo_dim: dim,
      topo_metric: metric,
      topo_case: case_val,
      topo_center_x: 0,
      topo_center_y: 0,
      topo_center_z: 0,
      topo_center_w: 0,
    ),
    concept.name,
    source,
  )
}

fn reload_extension(model: Model) -> #(Model, Effect(Msg)) {
  case topology.find(model.selected) {
    Some(concept) ->
      load_topology(
        model,
        concept,
        model.topo_dim,
        model.topo_metric,
        model.topo_case,
      )
    None -> #(model, effect.none())
  }
}

// Re-run the current source and push a new drawing, or surface an error toast.
fn refresh(model: Model, source: String, restart: Bool) -> #(Model, Effect(Msg)) {
  case run_source(model.shape_slider, eval_source(model, source)) {
    Ok(paths) -> {
      let next = Model(..model, source: source, error: None)
      let draw = paths_to_drawing(next, paths)
      let effects = case restart {
        True ->
          effect.batch([restart_effect(), draw, sync_view_controls(next)])
        False -> effect.batch([draw, sync_view_controls(next)])
      }
      #(next, effects)
    }
    Error(msg) -> #(
      Model(..model, source: source, error: Some(msg)),
      effect.none(),
    )
  }
}

// ── Update ─────────────────────────────────────────────────────────────────────

pub fn update(model: Model, msg: Msg) -> #(Model, Effect(Msg)) {
  case msg {
    ToggleCode -> #(Model(..model, code_open: !model.code_open), effect.none())

    DismissError -> #(Model(..model, error: None), effect.none())

    // Reset to t=0 and pause — press ▶ to draw again. Loading a drawing still
    // auto-plays (see load_drawing).
    Restart -> {
      let next = Model(..model, paused: True)
      #(next, effect.batch([restart_effect(), apply_speed(0.0)]))
    }

    Play -> {
      let next = Model(..model, paused: False)
      #(next, apply_speed(effective_speed(next)))
    }

    Pause -> {
      let next = Model(..model, paused: True)
      #(next, apply_speed(effective_speed(next)))
    }

    // After each keystroke, evaluate, update the selected drawing, and persist.
    SetCode(text) -> {
      let library = data.upsert(model.library, model.selected, text)
      let #(next, draw_effect) =
        refresh(Model(..model, library: library), text, True)
      #(next, effect.batch([persist_library(library, model.selected), draw_effect]))
    }

    // Re-run draw with the new shape_slider value and push paths to the canvas.
    // Growing ε on r-neighborhoods may push the center inward so U stays in M.
    SetShapeSlider(value) -> {
      let value = case topology.find(model.selected) {
        Some(concept) ->
          topology.clamp_shape_slider(concept, model.topo_metric, value)
        None -> value
      }
      let next = with_clamped_center(Model(..model, shape_slider: value))
      refresh(next, next.source, False)
    }

    SetSpeed(rate) -> {
      let next = Model(..model, speed: rate)
      #(next, apply_speed(effective_speed(next)))
    }

    SelectDrawing(name) ->
      case name == topology.drawing_option {
        True -> {
          let concept = case topology.find(model.selected) {
            Some(c) -> c
            None -> topology.default_concept()
          }
          load_topology(
            model,
            concept,
            model.topo_dim,
            model.topo_metric,
            model.topo_case,
          )
        }
        False ->
          case data.find(model.library, name) {
            Ok(Drawing(_, source)) -> load_drawing(model, name, source)
            Error(Nil) -> #(model, effect.none())
          }
      }

    SelectTopology(name) ->
      case topology.find(name) {
        Some(concept) ->
          load_topology(
            model,
            concept,
            model.topo_dim,
            model.topo_metric,
            model.topo_case,
          )
        None -> #(model, effect.none())
      }

    SetTopoDimension(dim) -> {
      let #(m, e) = reload_extension(Model(..model, topo_dim: dim))
      #(m, effect.batch([e, sync_view_controls(m)]))
    }

    SetTopoMetric(metric) -> {
      let metric = case topology.find(model.selected) {
        Some(concept) -> topology.clamp_metric(concept, metric)
        None -> metric
      }
      reload_extension(Model(..model, topo_metric: metric))
    }

    // Case is injected at eval time — refresh in place, no remount / restart.
    SetTopoCase(value) -> {
      let value = case topology.find(model.selected) {
        Some(concept) ->
          case topology.uses_set_dimension(concept) {
            True -> topology.clamp_cover_dim(value, model.topo_dim)
            False -> value
          }
        None -> value
      }
      refresh(Model(..model, topo_case: value), model.source, False)
    }

    TopoOrbit(dx, dy) ->
      case orbit_enabled(model) {
        False -> #(model, effect.none())
        True -> {
          let yaw = model.topo_yaw + float.round(dx)
          let pitch =
            clamp_int(model.topo_pitch + float.round(0.0 -. dy), -80, 80)
          refresh(
            Model(..model, topo_yaw: yaw, topo_pitch: pitch),
            model.source,
            False,
          )
        }
      }

    TopoPan(dx, dy, dz, dw) ->
      case is_r_neighborhood(model) {
        False -> #(model, effect.none())
        True -> {
          let next =
            with_clamped_center(
              Model(
                ..model,
                topo_center_x: model.topo_center_x + float.round(dx),
                topo_center_y: model.topo_center_y + float.round(dy),
                topo_center_z: model.topo_center_z + float.round(dz),
                topo_center_w: model.topo_center_w + float.round(dw),
              ),
            )
          refresh(next, next.source, False)
        }
      }

    TopoPick(x, y, z, w) ->
      case is_r_neighborhood(model), model.topo_metric {
        True, topology.Discrete -> {
          let next =
            with_clamped_center(
              Model(
                ..model,
                topo_center_x: float.round(x),
                topo_center_y: float.round(y),
                topo_center_z: float.round(z),
                topo_center_w: float.round(w),
              ),
            )
          refresh(next, next.source, False)
        }
        _, _ -> #(model, effect.none())
      }

    TopoZoomIn -> #(
      model,
      effect.from(fn(_dispatch) {
        let _ = render.zoom_by(1.15)
        Nil
      }),
    )

    TopoZoomOut -> #(
      model,
      effect.from(fn(_dispatch) {
        let _ = render.zoom_by(0.87)
        Nil
      }),
    )

    TopoResetView -> {
      let next =
        Model(
          ..model,
          topo_yaw: 20,
          topo_pitch: -12,
          topo_center_x: 0,
          topo_center_y: 0,
          topo_center_z: 0,
          topo_center_w: 0,
        )
      let #(m, e) = refresh(next, next.source, False)
      #(
        m,
        effect.batch([
          e,
          effect.from(fn(_dispatch) {
            let _ = render.reset_view_zoom()
            Nil
          }),
        ]),
      )
    }

    NewDrawing ->
      case data.prompt_new_name(model.library) {
        Error(Nil) -> #(model, effect.none())
        Ok(name) -> {
          let library = data.upsert(model.library, name, blank_drawing)
          load_drawing(Model(..model, library: library), name, blank_drawing)
        }
      }
  }
}

// ── View ──────────────────────────────────────────────────────────────────
//
// Two side-by-side panes: the code editor on the left and its rendered output on
// the right. The code column can be hidden to expand the right pane.

pub fn view(model: Model) -> Element(Msg) {
  let app_class = case model.code_open {
    True -> "app"
    False -> "app code-hidden"
  }
  // The code column still exists even when hidden (CSS collapses it) so the
  // mounted CodeMirror editor keeps its state across show/hide.
  html.div([attr.class(app_class)], [
    html.div([attr.class("code-col")], [
      editor.view_panel(ToggleCode),
    ]),
    view_anim(model),
  ])
}

fn view_anim(model: Model) -> Element(Msg) {
  // Controls and captions dock outside the canvas stage so they never cover
  // the drawing.
  html.div([attr.class("canvas-area")], [
    view_reveal_code(model),
    view_controls(model),
    html.div([attr.class("canvas-stage")], [
      html.canvas([
        attr.id("animation-canvas"),
        attr.class("canvas"),
      ]),
      view_error_toast(model),
    ]),
    view_topology_caption(model),
  ])
}

fn view_controls(model: Model) -> Element(Msg) {
  html.div(
    [attr.class("controls")],
    list.append(
      [view_drawing_select(model)],
      list.append(view_extension_select(model), [
        view_shape_control(model),
        view_case_slider(model),
        view_zoom_controls(model),
        view_speed_slider(model),
        html.div([attr.class("playback-btns")], [
          html.button(
            [
              attr.class(case model.paused {
                True -> "icon-btn"
                False -> "icon-btn icon-btn-active"
              }),
              attr.attribute("title", "play"),
              event.on_click(Play),
            ],
            [html.text("▶")],
          ),
          html.button(
            [
              attr.class(case model.paused {
                True -> "icon-btn icon-btn-active"
                False -> "icon-btn"
              }),
              attr.attribute("title", "pause"),
              event.on_click(Pause),
            ],
            [html.text("⏸")],
          ),
          html.button(
            [
              attr.class("icon-btn"),
              attr.attribute("title", "restart (paused until play)"),
              event.on_click(Restart),
            ],
            [html.text("↻")],
          ),
        ]),
      ]),
    ),
  )
}

fn view_dim_select(model: Model) -> Element(Msg) {
  let dim_options =
    list.map([topology.Dim2, topology.Dim3, topology.Dim4], fn(dim) {
      let label = case topology.find(model.selected) {
        Some(concept) -> topology.dimension_label_for(concept, dim)
        None -> topology.dimension_label(dim)
      }
      html.option(
        [
          attr.value(topology.dimension_value(dim)),
          attr.selected(dim == model.topo_dim),
        ],
        label,
      )
    })
  html.label([attr.class("control")], [
    html.span([attr.class("control-label")], [html.text("dimension")]),
    html.select(
      [
        attr.attribute("data-test-id", "topology-dimension"),
        attr.attribute("title", "ambient dimension"),
        event.on_input(fn(raw) {
          SetTopoDimension(topology.parse_dimension(raw))
        }),
      ],
      dim_options,
    ),
  ])
}

// Shown while a topology concept is active.
fn view_extension_select(model: Model) -> List(Element(Msg)) {
  case topology.find(model.selected) {
    None -> []
    Some(concept) -> {
      let concept_options =
        list.map(topology.concepts, fn(c) {
          html.option(
            [attr.value(c.name), attr.selected(c.name == model.selected)],
            c.title,
          )
        })
      let metric_options =
        list.map(topology.metrics_for(concept), fn(metric) {
          html.option(
            [
              attr.value(topology.metric_value(metric)),
              attr.selected(metric == model.topo_metric),
            ],
            topology.metric_label(metric),
          )
        })
      [
        html.label([attr.class("control")], [
          html.span([attr.class("control-label")], [html.text("concept")]),
          html.select(
            [
              attr.attribute("data-test-id", "topology-select"),
              attr.attribute("title", "point-set topology concept"),
              event.on_input(SelectTopology),
            ],
            concept_options,
          ),
        ]),
        html.label([attr.class("control")], [
          html.span([attr.class("control-label")], [html.text("metric")]),
          html.select(
            [
              attr.attribute("data-test-id", "topology-metric"),
              attr.attribute("title", "metric on M"),
              event.on_input(fn(raw) {
                SetTopoMetric(topology.parse_metric(raw))
              }),
            ],
            metric_options,
          ),
        ]),
        view_dim_select(model),
      ]
    }
  }
}

fn view_case_slider(model: Model) -> Element(Msg) {
  let label = case topology.find(model.selected) {
    Some(concept) ->
      case topology.uses_center_drag(concept) {
        True -> None
        False ->
          case topology.shows_case_slider(concept, model.topo_metric) {
            True -> Some(concept)
            False -> None
          }
      }
    None -> None
  }
  case label {
    None -> element.none()
    Some(concept) -> {
      let #(case_val, case_max) = case topology.uses_set_dimension(concept) {
        True -> {
          let max = topology.cover_dim_max(model.topo_dim)
          #(topology.clamp_cover_dim(model.topo_case, model.topo_dim), max)
        }
        False -> #(model.topo_case, 100)
      }
      html.label([attr.class("control")], [
        html.span([attr.class("control-label")], [
          html.text(concept.case_label <> " " <> int.to_string(case_val)),
        ]),
        html.input([
          attr.type_("range"),
          attr.min("0"),
          attr.max(int.to_string(case_max)),
          attr.step("1"),
          attr.value(int.to_string(case_val)),
          attr.attribute("data-test-id", "topology-case-slider"),
          event.on_input(fn(raw) {
            SetTopoCase(result.unwrap(int.parse(raw), model.topo_case))
          }),
        ]),
      ])
    }
  }
}

fn view_zoom_controls(model: Model) -> Element(Msg) {
  let hint = case is_r_neighborhood(model) {
    True ->
      case orbit_enabled(model) {
        True -> "view · drag near ball to move · drag to orbit · scroll zoom"
        False -> "view · drag move · scroll zoom"
      }
    False ->
      case orbit_enabled(model) {
        True -> "view · drag orbit · scroll zoom"
        False -> "view · scroll zoom"
      }
  }
  html.div([attr.class("control view-zoom")], [
    html.span([attr.class("control-label")], [html.text(hint)]),
    html.div([attr.class("zoom-btns")], [
      html.button(
        [
          attr.class("icon-btn"),
          attr.attribute("title", "zoom out"),
          attr.attribute("data-test-id", "topo-zoom-out"),
          event.on_click(TopoZoomOut),
        ],
        [html.text("−")],
      ),
      html.button(
        [
          attr.class("icon-btn"),
          attr.attribute("title", "zoom in"),
          attr.attribute("data-test-id", "topo-zoom-in"),
          event.on_click(TopoZoomIn),
        ],
        [html.text("+")],
      ),
      html.button(
        [
          attr.class("icon-btn"),
          attr.attribute("title", "reset view"),
          attr.attribute("data-test-id", "topo-reset-view"),
          event.on_click(TopoResetView),
        ],
        [html.text("⟲")],
      ),
    ]),
  ])
}

fn view_interaction_blurb(model: Model) -> String {
  case is_r_neighborhood(model) {
    True ->
      case model.topo_metric, model.topo_dim {
        topology.Discrete, topology.Dim2 ->
          "click a point to choose x · scroll to zoom"
        topology.Discrete, _ ->
          "click a point to choose x · drag elsewhere to orbit · scroll to zoom"
        _, topology.Dim2 -> "drag to move center · scroll to zoom"
        _, _ ->
          "drag near ball to move · drag elsewhere to orbit · scroll to zoom"
      }
    False ->
      case topology.find(model.selected) {
        Some(concept) -> topology.dimension_blurb_for(concept, model.topo_dim)
        None -> topology.dimension_blurb(model.topo_dim)
      }
  }
}

fn view_topology_caption(model: Model) -> Element(Msg) {
  case topology.find(model.selected) {
    Some(concept) ->
      extension_caption(
        "point-set topology · "
          <> topology.metric_blurb(model.topo_metric)
          <> " · "
          <> view_interaction_blurb(model),
        concept.title,
        concept.blurb,
        list.map(concept.legend, fn(e) { #(e.symbol, e.meaning) }),
      )
    None -> element.none()
  }
}

fn extension_caption(
  kicker: String,
  title: String,
  blurb: String,
  legend: List(#(String, String)),
) -> Element(Msg) {
  html.details([attr.class("topo-caption")], [
    html.summary([attr.class("topo-caption-summary")], [
      html.span([attr.class("topo-caption-kicker")], [html.text(kicker)]),
      html.strong([attr.class("topo-caption-title")], [html.text(title)]),
    ]),
    html.div([attr.class("topo-caption-body")], [
      html.p([attr.class("topo-caption-blurb")], [html.text(blurb)]),
      html.ul(
        [attr.class("topo-legend")],
        list.map(legend, fn(entry) {
          let #(sym, mean) = entry
          html.li([attr.class("topo-legend-row")], [
            html.code([attr.class("topo-legend-sym")], [html.text(sym)]),
            html.span([attr.class("topo-legend-mean")], [html.text(mean)]),
          ])
        }),
      ),
      html.div([attr.class("topo-swatches")], [
        color_swatch("#7a8aaa", "m / w−"),
        color_swatch("#8ec8ff", "w+ cube"),
        color_swatch("#f0a05a", "u open"),
        color_swatch("#6ec8e0", "labels"),
        color_swatch("#ff7a9a", "marks"),
        color_swatch("#9ddb7a", "paths"),
        color_swatch("#d4a0ff", "k sets"),
      ]),
    ]),
  ])
}

fn color_swatch(color: String, label: String) -> Element(Msg) {
  html.span([attr.class("topo-swatch")], [
    html.span(
      [
        attr.class("topo-swatch-chip"),
        attr.style("background", color),
      ],
      [],
    ),
    html.span([attr.class("topo-swatch-label")], [html.text(label)]),
  ])
}

fn view_drawing_select(model: Model) -> Element(Msg) {
  let in_topology = topology.is_concept(model.selected)
  let regular =
    list.filter(model.library, fn(drawing) { !is_extension(drawing.name) })
  let options =
    list.append(
      list.map(regular, fn(drawing) {
        html.option(
          [
            attr.value(drawing.name),
            attr.selected(!in_topology && drawing.name == model.selected),
          ],
          drawing.name,
        )
      }),
      [
        html.option(
          [
            attr.value(topology.drawing_option),
            attr.selected(in_topology),
          ],
          "point-set topology",
        ),
      ],
    )
  html.label([attr.class("control")], [
    html.span([attr.class("control-label")], [html.text("drawing")]),
    html.div([attr.class("drawing-picker")], [
      html.select(
        [
          attr.attribute("data-test-id", "drawing-select"),
          event.on_input(SelectDrawing),
        ],
        options,
      ),
      html.button(
        [
          attr.class("icon-btn"),
          attr.attribute("title", "new drawing"),
          event.on_click(NewDrawing),
        ],
        [html.text("+")],
      ),
    ]),
  ])
}

fn active_shape_control(model: Model) -> Option(topology.ShapeControl) {
  case topology.find(model.selected) {
    Some(concept) -> Some(topology.shape_control(concept, model.topo_metric))
    None -> None
  }
}

fn view_shape_control(model: Model) -> Element(Msg) {
  case active_shape_control(model) {
    Some(topology.Binary(off_label, on_label)) ->
      view_shape_switch(model, off_label, on_label)
    Some(topology.Continuous(label)) -> {
      let #(lo, hi) = case topology.find(model.selected) {
        Some(concept) ->
          topology.shape_slider_bounds(concept, model.topo_metric)
        None -> #(0, 100)
      }
      // Discrete open cover: slider 1…5, but the drawing uses side² sets.
      let shown = case topology.find(model.selected) {
        Some(concept) ->
          case concept.name, model.topo_metric {
            "topo_open_cover", topology.Discrete ->
              model.shape_slider * model.shape_slider
            _, _ -> model.shape_slider
          }
        None -> model.shape_slider
      }
      view_shape_slider(
        label <> " " <> int.to_string(shown),
        model,
        lo,
        hi,
      )
    }
    Some(topology.Hidden) -> element.none()
    None ->
      view_shape_slider(
        "shape " <> int.to_string(model.shape_slider),
        model,
        0,
        100,
      )
  }
}

fn view_shape_switch(
  model: Model,
  off_label: String,
  on_label: String,
) -> Element(Msg) {
  let on = model.shape_slider >= 50
  html.div([attr.class("control shape-switch")], [
    html.span([attr.class("control-label")], [
      html.text(case on {
        True -> on_label
        False -> off_label
      }),
    ]),
    html.div([attr.class("switch-row")], [
      html.span(
        [
          attr.class(case on {
            True -> "switch-side"
            False -> "switch-side switch-side-active"
          }),
        ],
        [html.text(off_label)],
      ),
      html.label(
        [
          attr.class(case on {
            True -> "switch switch-on"
            False -> "switch"
          }),
          attr.attribute("title", case on {
            True -> on_label
            False -> off_label
          }),
        ],
        [
          html.input([
            attr.type_("checkbox"),
            attr.class("switch-input"),
            attr.checked(on),
            attr.attribute("data-test-id", "shape-switch"),
            attr.attribute("aria-label", on_label <> " / " <> off_label),
            event.on_check(fn(checked) {
              SetShapeSlider(case checked {
                True -> 100
                False -> 0
              })
            }),
          ]),
          html.span([attr.class("switch-track")], [
            html.span([attr.class("switch-thumb")], []),
          ]),
        ],
      ),
      html.span(
        [
          attr.class(case on {
            True -> "switch-side switch-side-active"
            False -> "switch-side"
          }),
        ],
        [html.text(on_label)],
      ),
    ]),
  ])
}

fn view_shape_slider(
  label: String,
  model: Model,
  min: Int,
  max: Int,
) -> Element(Msg) {
  html.label([attr.class("control")], [
    html.span([attr.class("control-label")], [html.text(label)]),
    html.input([
      attr.type_("range"),
      attr.min(int.to_string(min)),
      attr.max(int.to_string(max)),
      attr.step("1"),
      attr.value(int.to_string(model.shape_slider)),
      attr.attribute("data-test-id", "shape-slider"),
      event.on_input(fn(raw) {
        SetShapeSlider(result.unwrap(int.parse(raw), model.shape_slider))
      }),
    ]),
  ])
}

fn view_speed_slider(model: Model) -> Element(Msg) {
  // Slider runs from -200% (reverse) through 0 (pause) to 200% (fast forward).
  let percent = float.round(model.speed *. 100.0)
  html.label([attr.class("control")], [
    html.span([attr.class("control-label")], [
      html.text("speed " <> int.to_string(percent) <> "%"),
    ]),
    html.input([
      attr.type_("range"),
      attr.min("-200"),
      attr.max("200"),
      attr.step("5"),
      attr.value(int.to_string(percent)),
      attr.attribute("data-test-id", "speed-slider"),
      event.on_input(fn(raw) {
        let pct = result.unwrap(int.parse(raw), percent)
        SetSpeed(int.to_float(pct) /. 100.0)
      }),
    ]),
  ])
}

fn view_error_toast(model: Model) -> Element(Msg) {
  case model.error {
    None -> element.none()
    Some(msg) ->
      html.div([attr.class("error-toast"), attr.role("alert")], [
        html.div([attr.class("error-toast-body")], [
          html.strong([attr.class("error-toast-title")], [html.text("error")]),
          html.p([attr.class("error-toast-msg")], [html.text(msg)]),
        ]),
        html.button(
          [
            attr.class("error-toast-close"),
            attr.attribute("title", "dismiss"),
            attr.attribute("aria-label", "dismiss error"),
            event.on_click(DismissError),
          ],
          [html.text("×")],
        ),
      ])
  }
}

// The button that brings the code column back, overlaid on the top-left of the
// right pane. Nothing is rendered while the column is already showing (its own
// header holds the button that hides it).
fn view_reveal_code(model: Model) -> Element(Msg) {
  case model.code_open {
    True -> element.none()
    False ->
      html.button(
        [
          attr.class("icon-btn reveal-code"),
          attr.attribute("title", "show code"),
          event.on_click(ToggleCode),
        ],
        [html.text("⟩")],
      )
  }
}

// ── Main ───────────────────────────────────────────────────────────────────────

pub fn main() -> Nil {
  let app = lustre.application(init, update, view)
  let assert Ok(_) = lustre.start(app, "#app", Nil)
  Nil
}
