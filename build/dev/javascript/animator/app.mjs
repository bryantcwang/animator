//# sourceMappingURL=app.mjs.map
import * as $float from "../gleam_stdlib/gleam/float.mjs";
import * as $int from "../gleam_stdlib/gleam/int.mjs";
import * as $list from "../gleam_stdlib/gleam/list.mjs";
import * as $option from "../gleam_stdlib/gleam/option.mjs";
import { Some, Option$None$const } from "../gleam_stdlib/gleam/option.mjs";
import * as $result from "../gleam_stdlib/gleam/result.mjs";
import * as $lustre from "../lustre/lustre.mjs";
import * as $attr from "../lustre/lustre/attribute.mjs";
import * as $effect from "../lustre/lustre/effect.mjs";
import * as $element from "../lustre/lustre/element.mjs";
import * as $html from "../lustre/lustre/element/html.mjs";
import * as $event from "../lustre/lustre/event.mjs";
import * as $builtins from "./builtins.mjs";
import * as $data from "./data.mjs";
import { Drawing } from "./data.mjs";
import * as $drawing from "./drawing.mjs";
import * as $editor from "./editor.mjs";
import * as $errors from "./errors.mjs";
import {
  Ok,
  Empty as $Empty,
  List$Empty$const as $List$Empty$const,
  prepend as listPrepend,
  CustomType as $CustomType,
  makeError,
  isEqual,
} from "./gleam.mjs";
import * as $parser from "./parser.mjs";
import * as $render from "./render.mjs";
import * as $shape from "./shape.mjs";
import * as $topology from "./topology.mjs";

const FILEPATH = "src/app.gleam";

export class Model extends $CustomType {
  constructor(source, code_open, shape_slider, speed, paused, library, selected, topo_dim, topo_metric, topo_case, topo_center_x, topo_center_y, topo_center_z, topo_center_w, topo_yaw, topo_pitch, error) {
    super();
    this.source = source;
    this.code_open = code_open;
    this.shape_slider = shape_slider;
    this.speed = speed;
    this.paused = paused;
    this.library = library;
    this.selected = selected;
    this.topo_dim = topo_dim;
    this.topo_metric = topo_metric;
    this.topo_case = topo_case;
    this.topo_center_x = topo_center_x;
    this.topo_center_y = topo_center_y;
    this.topo_center_z = topo_center_z;
    this.topo_center_w = topo_center_w;
    this.topo_yaw = topo_yaw;
    this.topo_pitch = topo_pitch;
    this.error = error;
  }
}
export const Model$Model = (source, code_open, shape_slider, speed, paused, library, selected, topo_dim, topo_metric, topo_case, topo_center_x, topo_center_y, topo_center_z, topo_center_w, topo_yaw, topo_pitch, error) =>
  new Model(source,
  code_open,
  shape_slider,
  speed,
  paused,
  library,
  selected,
  topo_dim,
  topo_metric,
  topo_case,
  topo_center_x,
  topo_center_y,
  topo_center_z,
  topo_center_w,
  topo_yaw,
  topo_pitch,
  error);
export const Model$isModel = (value) => value instanceof Model;
export const Model$Model$source = (value) => value.source;
export const Model$Model$0 = (value) => value.source;
export const Model$Model$code_open = (value) => value.code_open;
export const Model$Model$1 = (value) => value.code_open;
export const Model$Model$shape_slider = (value) => value.shape_slider;
export const Model$Model$2 = (value) => value.shape_slider;
export const Model$Model$speed = (value) => value.speed;
export const Model$Model$3 = (value) => value.speed;
export const Model$Model$paused = (value) => value.paused;
export const Model$Model$4 = (value) => value.paused;
export const Model$Model$library = (value) => value.library;
export const Model$Model$5 = (value) => value.library;
export const Model$Model$selected = (value) => value.selected;
export const Model$Model$6 = (value) => value.selected;
export const Model$Model$topo_dim = (value) => value.topo_dim;
export const Model$Model$7 = (value) => value.topo_dim;
export const Model$Model$topo_metric = (value) => value.topo_metric;
export const Model$Model$8 = (value) => value.topo_metric;
export const Model$Model$topo_case = (value) => value.topo_case;
export const Model$Model$9 = (value) => value.topo_case;
export const Model$Model$topo_center_x = (value) => value.topo_center_x;
export const Model$Model$10 = (value) => value.topo_center_x;
export const Model$Model$topo_center_y = (value) => value.topo_center_y;
export const Model$Model$11 = (value) => value.topo_center_y;
export const Model$Model$topo_center_z = (value) => value.topo_center_z;
export const Model$Model$12 = (value) => value.topo_center_z;
export const Model$Model$topo_center_w = (value) => value.topo_center_w;
export const Model$Model$13 = (value) => value.topo_center_w;
export const Model$Model$topo_yaw = (value) => value.topo_yaw;
export const Model$Model$14 = (value) => value.topo_yaw;
export const Model$Model$topo_pitch = (value) => value.topo_pitch;
export const Model$Model$15 = (value) => value.topo_pitch;
export const Model$Model$error = (value) => value.error;
export const Model$Model$16 = (value) => value.error;

export class SetCode extends $CustomType {
  constructor($0) {
    super();
    this[0] = $0;
  }
}
export const Msg$SetCode = ($0) => new SetCode($0);
export const Msg$isSetCode = (value) => value instanceof SetCode;
export const Msg$SetCode$0 = (value) => value[0];

export class ToggleCode extends $CustomType {}
export const Msg$ToggleCode$const = new ToggleCode();
export const Msg$ToggleCode = () => Msg$ToggleCode$const;
export const Msg$isToggleCode = (value) => value instanceof ToggleCode;

export class SetShapeSlider extends $CustomType {
  constructor($0) {
    super();
    this[0] = $0;
  }
}
export const Msg$SetShapeSlider = ($0) => new SetShapeSlider($0);
export const Msg$isSetShapeSlider = (value) => value instanceof SetShapeSlider;
export const Msg$SetShapeSlider$0 = (value) => value[0];

export class SetSpeed extends $CustomType {
  constructor($0) {
    super();
    this[0] = $0;
  }
}
export const Msg$SetSpeed = ($0) => new SetSpeed($0);
export const Msg$isSetSpeed = (value) => value instanceof SetSpeed;
export const Msg$SetSpeed$0 = (value) => value[0];

export class Play extends $CustomType {}
export const Msg$Play$const = new Play();
export const Msg$Play = () => Msg$Play$const;
export const Msg$isPlay = (value) => value instanceof Play;

export class Pause extends $CustomType {}
export const Msg$Pause$const = new Pause();
export const Msg$Pause = () => Msg$Pause$const;
export const Msg$isPause = (value) => value instanceof Pause;

export class Restart extends $CustomType {}
export const Msg$Restart$const = new Restart();
export const Msg$Restart = () => Msg$Restart$const;
export const Msg$isRestart = (value) => value instanceof Restart;

export class SelectDrawing extends $CustomType {
  constructor($0) {
    super();
    this[0] = $0;
  }
}
export const Msg$SelectDrawing = ($0) => new SelectDrawing($0);
export const Msg$isSelectDrawing = (value) => value instanceof SelectDrawing;
export const Msg$SelectDrawing$0 = (value) => value[0];

export class SelectTopology extends $CustomType {
  constructor($0) {
    super();
    this[0] = $0;
  }
}
export const Msg$SelectTopology = ($0) => new SelectTopology($0);
export const Msg$isSelectTopology = (value) => value instanceof SelectTopology;
export const Msg$SelectTopology$0 = (value) => value[0];

export class SetTopoDimension extends $CustomType {
  constructor($0) {
    super();
    this[0] = $0;
  }
}
export const Msg$SetTopoDimension = ($0) => new SetTopoDimension($0);
export const Msg$isSetTopoDimension = (value) =>
  value instanceof SetTopoDimension;
export const Msg$SetTopoDimension$0 = (value) => value[0];

export class SetTopoMetric extends $CustomType {
  constructor($0) {
    super();
    this[0] = $0;
  }
}
export const Msg$SetTopoMetric = ($0) => new SetTopoMetric($0);
export const Msg$isSetTopoMetric = (value) => value instanceof SetTopoMetric;
export const Msg$SetTopoMetric$0 = (value) => value[0];

export class SetTopoCase extends $CustomType {
  constructor($0) {
    super();
    this[0] = $0;
  }
}
export const Msg$SetTopoCase = ($0) => new SetTopoCase($0);
export const Msg$isSetTopoCase = (value) => value instanceof SetTopoCase;
export const Msg$SetTopoCase$0 = (value) => value[0];

export class TopoOrbit extends $CustomType {
  constructor($0, $1) {
    super();
    this[0] = $0;
    this[1] = $1;
  }
}
export const Msg$TopoOrbit = ($0, $1) => new TopoOrbit($0, $1);
export const Msg$isTopoOrbit = (value) => value instanceof TopoOrbit;
export const Msg$TopoOrbit$0 = (value) => value[0];
export const Msg$TopoOrbit$1 = (value) => value[1];

export class TopoPan extends $CustomType {
  constructor($0, $1, $2, $3) {
    super();
    this[0] = $0;
    this[1] = $1;
    this[2] = $2;
    this[3] = $3;
  }
}
export const Msg$TopoPan = ($0, $1, $2, $3) => new TopoPan($0, $1, $2, $3);
export const Msg$isTopoPan = (value) => value instanceof TopoPan;
export const Msg$TopoPan$0 = (value) => value[0];
export const Msg$TopoPan$1 = (value) => value[1];
export const Msg$TopoPan$2 = (value) => value[2];
export const Msg$TopoPan$3 = (value) => value[3];

/**
 * Absolute ambient center from clicking a discrete lattice point.
 */
export class TopoPick extends $CustomType {
  constructor($0, $1, $2, $3) {
    super();
    this[0] = $0;
    this[1] = $1;
    this[2] = $2;
    this[3] = $3;
  }
}
export const Msg$TopoPick = ($0, $1, $2, $3) => new TopoPick($0, $1, $2, $3);
export const Msg$isTopoPick = (value) => value instanceof TopoPick;
export const Msg$TopoPick$0 = (value) => value[0];
export const Msg$TopoPick$1 = (value) => value[1];
export const Msg$TopoPick$2 = (value) => value[2];
export const Msg$TopoPick$3 = (value) => value[3];

export class TopoZoomIn extends $CustomType {}
export const Msg$TopoZoomIn$const = new TopoZoomIn();
export const Msg$TopoZoomIn = () => Msg$TopoZoomIn$const;
export const Msg$isTopoZoomIn = (value) => value instanceof TopoZoomIn;

export class TopoZoomOut extends $CustomType {}
export const Msg$TopoZoomOut$const = new TopoZoomOut();
export const Msg$TopoZoomOut = () => Msg$TopoZoomOut$const;
export const Msg$isTopoZoomOut = (value) => value instanceof TopoZoomOut;

export class TopoResetView extends $CustomType {}
export const Msg$TopoResetView$const = new TopoResetView();
export const Msg$TopoResetView = () => Msg$TopoResetView$const;
export const Msg$isTopoResetView = (value) => value instanceof TopoResetView;

export class NewDrawing extends $CustomType {}
export const Msg$NewDrawing$const = new NewDrawing();
export const Msg$NewDrawing = () => Msg$NewDrawing$const;
export const Msg$isNewDrawing = (value) => value instanceof NewDrawing;

export class DismissError extends $CustomType {}
export const Msg$DismissError$const = new DismissError();
export const Msg$DismissError = () => Msg$DismissError$const;
export const Msg$isDismissError = (value) => value instanceof DismissError;

const blank_drawing = "fn draw(shape_slider: Int) -> List(Path) {\n  []\n}\n";

const stroke_color = "#e8d8b0";

/**
 * Your app's public address, once you've deployed it in Problem 13, such as
 * "https://your-username.github.io/animator/".
 */
export const public_url = "";

/**
 * Set to True if you would like your app's URL included in the course gallery.
 */
export const include_app_in_gallery = false;

/**
 * A link to your video from Problem 14, which anyone with the link can watch.
 */
export const video_url = "";

/**
 * Set to True if you would like your video included in the course gallery.
 */
export const include_video_in_gallery = false;

function first_name(library) {
  if (library instanceof $Empty) {
    return "drawing";
  } else {
    let name = library.head.name;
    return name;
  }
}

function initial_selected(library) {
  let $ = $data.load_selected();
  if ($ instanceof Ok) {
    let name = $[0];
    let $1 = $data.find(library, name);
    if ($1 instanceof Ok) {
      return name;
    } else {
      return first_name(library);
    }
  } else {
    return first_name(library);
  }
}

export function init(_) {
  let library = $data.load_library();
  let selected = initial_selected(library);
  let _block;
  let $ = $data.find(library, selected);
  if ($ instanceof Ok) {
    let source = $[0].source;
    _block = source;
  } else {
    _block = blank_drawing;
  }
  let source = _block;
  return [
    new Model(
      source,
      true,
      10,
      1.0,
      false,
      library,
      selected,
      $topology.Dimension$Dim2$const,
      $topology.Metric$Euclidean$const,
      40,
      0,
      0,
      0,
      0,
      20,
      -12,
      Option$None$const,
    ),
    $effect.batch(
      listPrepend(
        $editor.mount(source, (var0) => { return new SetCode(var0); }),
        listPrepend(
          $render.mount_view_controls(
            (var0, var1) => { return new TopoOrbit(var0, var1); },
            (var0, var1, var2, var3) => {
              return new TopoPan(var0, var1, var2, var3);
            },
            (var0, var1, var2, var3) => {
              return new TopoPick(var0, var1, var2, var3);
            },
          ),
          listPrepend(
            $effect.from(
              (dispatch) => { return dispatch(new SetCode(source)); },
            ),
            $List$Empty$const,
          ),
        ),
      ),
    ),
  ];
}

function effective_speed(model) {
  let $ = model.paused;
  if ($) {
    return 0.0;
  } else {
    return model.speed;
  }
}

function run_source(shape_slider, source) {
  let $ = $parser.parse_program(source, $builtins.global_frame());
  if ($ instanceof Ok) {
    let program = $[0];
    let _pipe = $drawing.try_draw(shape_slider, program);
    return $result.map_error(_pipe, $errors.error_message);
  } else {
    return $;
  }
}

function is_extension(name) {
  return $topology.is_concept(name);
}

function is_r_neighborhood(model) {
  let $ = $topology.find(model.selected);
  if ($ instanceof Some) {
    let concept = $[0];
    return $topology.uses_center_drag(concept);
  } else {
    return false;
  }
}

function with_clamped_center(model) {
  let $ = is_r_neighborhood(model);
  if ($) {
    let $1 = $topology.clamp_neighborhood_center(
      model.topo_center_x,
      model.topo_center_y,
      model.topo_center_z,
      model.topo_center_w,
      model.topo_metric,
      model.topo_dim,
      model.shape_slider,
    );
    let cx = $1[0];
    let cy = $1[1];
    let cz = $1[2];
    let cw = $1[3];
    return new Model(
      model.source,
      model.code_open,
      model.shape_slider,
      model.speed,
      model.paused,
      model.library,
      model.selected,
      model.topo_dim,
      model.topo_metric,
      model.topo_case,
      cx,
      cy,
      cz,
      cw,
      model.topo_yaw,
      model.topo_pitch,
      model.error,
    );
  } else {
    return model;
  }
}

function path_color(topo, path) {
  if (topo) {
    let $ = $float.round(path.thickness);
    if ($ === 1) {
      return "#7a8aaa";
    } else if ($ === 2) {
      return "#f0a05a";
    } else if ($ === 3) {
      return "#6ec8e0";
    } else if ($ === 4) {
      return "#ff7a9a";
    } else if ($ === 5) {
      return "#9ddb7a";
    } else if ($ === 6) {
      return "#d4a0ff";
    } else if ($ === 7) {
      return "#8ec8ff";
    } else if ($ === 8) {
      return "#ff3b3b";
    } else {
      return stroke_color;
    }
  } else {
    return stroke_color;
  }
}

function paths_to_drawing(model, paths) {
  let colored = is_extension(model.selected);
  let rendered = $list.map(
    paths,
    (path) => { return $render.render_path(path, path_color(colored, path)); },
  );
  return $effect.from((_) => { return $render.set_drawing(rendered); });
}

function eval_source(model, source) {
  let $ = is_extension(model.selected);
  if ($) {
    let _block;
    let $1 = $topology.find(model.selected);
    if ($1 instanceof Some) {
      let concept = $1[0];
      let $2 = $topology.uses_set_dimension(concept);
      if ($2) {
        _block = $topology.clamp_cover_dim(model.topo_case, model.topo_dim);
      } else {
        _block = model.topo_case;
      }
    } else {
      _block = model.topo_case;
    }
    let case_val = _block;
    let _pipe = source;
    let _pipe$1 = $topology.with_case(_pipe, case_val);
    let _pipe$2 = $topology.with_center(
      _pipe$1,
      model.topo_center_x,
      model.topo_center_y,
      model.topo_center_z,
      model.topo_center_w,
    );
    return $topology.with_view(_pipe$2, model.topo_yaw, model.topo_pitch);
  } else {
    return source;
  }
}

function orbit_enabled(model) {
  let $ = $topology.find(model.selected);
  if ($ instanceof Some) {
    let concept = $[0];
    let $1 = concept.name;
    if ($1 === "topo_continuity") {
      return $topology.continuity_orbits(model.topo_dim);
    } else {
      let $2 = model.topo_dim;
      if ($2 instanceof $topology.Dim2) {
        return false;
      } else {
        return true;
      }
    }
  } else {
    return false;
  }
}

function dim_code(dim) {
  if (dim instanceof $topology.Dim2) {
    return 2;
  } else if (dim instanceof $topology.Dim3) {
    return 3;
  } else {
    return 4;
  }
}

function sync_view_controls(model) {
  let _block;
  let $ = is_r_neighborhood(model);
  if ($) {
    let $1 = orbit_enabled(model);
    if ($1) {
      _block = "near-pan";
    } else {
      _block = "pan";
    }
  } else {
    let $1 = orbit_enabled(model);
    if ($1) {
      _block = "orbit";
    } else {
      _block = "none";
    }
  }
  let mode = _block;
  let _block$1;
  let $1 = is_r_neighborhood(model);
  if ($1) {
    let r = $topology.neighborhood_radius(
      model.topo_metric,
      model.topo_dim,
      model.shape_slider,
    );
    let $2 = r > 0;
    if ($2) {
      _block$1 = r;
    } else {
      _block$1 = 40;
    }
  } else {
    _block$1 = 0;
  }
  let grab_r = _block$1;
  let _block$2;
  let $3 = is_r_neighborhood(model);
  if ($3) {
    let $4 = model.topo_metric;
    if ($4 instanceof $topology.Discrete) {
      _block$2 = $topology.discrete_lattice(model.topo_dim);
    } else {
      _block$2 = [0, 0];
    }
  } else {
    _block$2 = [0, 0];
  }
  let $2 = _block$2;
  let lat_n = $2[0];
  let lat_step = $2[1];
  return $effect.from(
    (_) => {
      $render.set_zoom_enabled(true);
      $render.set_drag_mode(mode);
      $render.set_pan_hit(
        model.topo_center_x,
        model.topo_center_y,
        model.topo_center_z,
        model.topo_center_w,
        grab_r,
        dim_code(model.topo_dim),
        model.topo_yaw,
        model.topo_pitch,
      );
      return $render.set_lattice_pick(
        lat_n,
        lat_step,
        dim_code(model.topo_dim),
        model.topo_yaw,
        model.topo_pitch,
      );
    },
  );
}

function clamp_int(n, lo, hi) {
  let $ = n < lo;
  if ($) {
    return lo;
  } else {
    let $1 = n > hi;
    if ($1) {
      return hi;
    } else {
      return n;
    }
  }
}

function apply_speed(rate) {
  return $effect.from((_) => { return $render.set_speed(rate); });
}

function restart_effect() {
  return $effect.from((_) => { return $render.reset_clock(); });
}

function persist_library(library, selected) {
  return $effect.from(
    (_) => {
      $data.save_library(library);
      return $data.save_selected(selected);
    },
  );
}

function refresh(model, source, restart) {
  let $ = run_source(model.shape_slider, eval_source(model, source));
  if ($ instanceof Ok) {
    let paths = $[0];
    let next = new Model(
      source,
      model.code_open,
      model.shape_slider,
      model.speed,
      model.paused,
      model.library,
      model.selected,
      model.topo_dim,
      model.topo_metric,
      model.topo_case,
      model.topo_center_x,
      model.topo_center_y,
      model.topo_center_z,
      model.topo_center_w,
      model.topo_yaw,
      model.topo_pitch,
      Option$None$const,
    );
    let draw = paths_to_drawing(next, paths);
    let _block;
    if (restart) {
      _block = $effect.batch(
        listPrepend(
          restart_effect(),
          listPrepend(
            draw,
            listPrepend(sync_view_controls(next), $List$Empty$const),
          ),
        ),
      );
    } else {
      _block = $effect.batch(
        listPrepend(
          draw,
          listPrepend(sync_view_controls(next), $List$Empty$const),
        ),
      );
    }
    let effects = _block;
    return [next, effects];
  } else {
    let msg = $[0];
    return [
      new Model(
        source,
        model.code_open,
        model.shape_slider,
        model.speed,
        model.paused,
        model.library,
        model.selected,
        model.topo_dim,
        model.topo_metric,
        model.topo_case,
        model.topo_center_x,
        model.topo_center_y,
        model.topo_center_z,
        model.topo_center_w,
        model.topo_yaw,
        model.topo_pitch,
        new Some(msg),
      ),
      $effect.none(),
    ];
  }
}

function load_drawing(model, name, source) {
  let $ = refresh(
    new Model(
      model.source,
      model.code_open,
      model.shape_slider,
      model.speed,
      false,
      model.library,
      name,
      model.topo_dim,
      model.topo_metric,
      model.topo_case,
      model.topo_center_x,
      model.topo_center_y,
      model.topo_center_z,
      model.topo_center_w,
      model.topo_yaw,
      model.topo_pitch,
      model.error,
    ),
    source,
    true,
  );
  let next = $[0];
  let draw_effect = $[1];
  return [
    next,
    $effect.batch(
      listPrepend(
        $editor.mount(source, (var0) => { return new SetCode(var0); }),
        listPrepend(
          persist_library(next.library, name),
          listPrepend(
            draw_effect,
            listPrepend(apply_speed(effective_speed(next)), $List$Empty$const),
          ),
        ),
      ),
    ),
  ];
}

function load_topology(model, concept, dim, metric, case_val) {
  let _block;
  let $ = $topology.uses_set_dimension(concept);
  if ($) {
    _block = $topology.clamp_cover_dim(case_val, dim);
  } else {
    _block = case_val;
  }
  let case_val$1 = _block;
  let metric$1 = $topology.clamp_metric(concept, metric);
  let shape = $topology.clamp_shape_slider(
    concept,
    metric$1,
    model.shape_slider,
  );
  let source = $topology.source_for(concept, dim, metric$1, case_val$1);
  let library = $data.upsert(model.library, concept.name, source);
  return load_drawing(
    new Model(
      model.source,
      model.code_open,
      shape,
      model.speed,
      model.paused,
      library,
      model.selected,
      dim,
      metric$1,
      case_val$1,
      0,
      0,
      0,
      0,
      model.topo_yaw,
      model.topo_pitch,
      model.error,
    ),
    concept.name,
    source,
  );
}

function reload_extension(model) {
  let $ = $topology.find(model.selected);
  if ($ instanceof Some) {
    let concept = $[0];
    return load_topology(
      model,
      concept,
      model.topo_dim,
      model.topo_metric,
      model.topo_case,
    );
  } else {
    return [model, $effect.none()];
  }
}

export function update(model, msg) {
  if (msg instanceof SetCode) {
    let text = msg[0];
    let library = $data.upsert(model.library, model.selected, text);
    let $ = refresh(
      new Model(
        model.source,
        model.code_open,
        model.shape_slider,
        model.speed,
        model.paused,
        library,
        model.selected,
        model.topo_dim,
        model.topo_metric,
        model.topo_case,
        model.topo_center_x,
        model.topo_center_y,
        model.topo_center_z,
        model.topo_center_w,
        model.topo_yaw,
        model.topo_pitch,
        model.error,
      ),
      text,
      true,
    );
    let next = $[0];
    let draw_effect = $[1];
    return [
      next,
      $effect.batch(
        listPrepend(
          persist_library(library, model.selected),
          listPrepend(draw_effect, $List$Empty$const),
        ),
      ),
    ];
  } else if (msg instanceof ToggleCode) {
    return [
      new Model(
        model.source,
        !model.code_open,
        model.shape_slider,
        model.speed,
        model.paused,
        model.library,
        model.selected,
        model.topo_dim,
        model.topo_metric,
        model.topo_case,
        model.topo_center_x,
        model.topo_center_y,
        model.topo_center_z,
        model.topo_center_w,
        model.topo_yaw,
        model.topo_pitch,
        model.error,
      ),
      $effect.none(),
    ];
  } else if (msg instanceof SetShapeSlider) {
    let value = msg[0];
    let _block;
    let $ = $topology.find(model.selected);
    if ($ instanceof Some) {
      let concept = $[0];
      _block = $topology.clamp_shape_slider(concept, model.topo_metric, value);
    } else {
      _block = value;
    }
    let value$1 = _block;
    let next = with_clamped_center(
      new Model(
        model.source,
        model.code_open,
        value$1,
        model.speed,
        model.paused,
        model.library,
        model.selected,
        model.topo_dim,
        model.topo_metric,
        model.topo_case,
        model.topo_center_x,
        model.topo_center_y,
        model.topo_center_z,
        model.topo_center_w,
        model.topo_yaw,
        model.topo_pitch,
        model.error,
      ),
    );
    return refresh(next, next.source, false);
  } else if (msg instanceof SetSpeed) {
    let rate = msg[0];
    let next = new Model(
      model.source,
      model.code_open,
      model.shape_slider,
      rate,
      model.paused,
      model.library,
      model.selected,
      model.topo_dim,
      model.topo_metric,
      model.topo_case,
      model.topo_center_x,
      model.topo_center_y,
      model.topo_center_z,
      model.topo_center_w,
      model.topo_yaw,
      model.topo_pitch,
      model.error,
    );
    return [next, apply_speed(effective_speed(next))];
  } else if (msg instanceof Play) {
    let next = new Model(
      model.source,
      model.code_open,
      model.shape_slider,
      model.speed,
      false,
      model.library,
      model.selected,
      model.topo_dim,
      model.topo_metric,
      model.topo_case,
      model.topo_center_x,
      model.topo_center_y,
      model.topo_center_z,
      model.topo_center_w,
      model.topo_yaw,
      model.topo_pitch,
      model.error,
    );
    return [next, apply_speed(effective_speed(next))];
  } else if (msg instanceof Pause) {
    let next = new Model(
      model.source,
      model.code_open,
      model.shape_slider,
      model.speed,
      true,
      model.library,
      model.selected,
      model.topo_dim,
      model.topo_metric,
      model.topo_case,
      model.topo_center_x,
      model.topo_center_y,
      model.topo_center_z,
      model.topo_center_w,
      model.topo_yaw,
      model.topo_pitch,
      model.error,
    );
    return [next, apply_speed(effective_speed(next))];
  } else if (msg instanceof Restart) {
    let next = new Model(
      model.source,
      model.code_open,
      model.shape_slider,
      model.speed,
      true,
      model.library,
      model.selected,
      model.topo_dim,
      model.topo_metric,
      model.topo_case,
      model.topo_center_x,
      model.topo_center_y,
      model.topo_center_z,
      model.topo_center_w,
      model.topo_yaw,
      model.topo_pitch,
      model.error,
    );
    return [
      next,
      $effect.batch(
        listPrepend(
          restart_effect(),
          listPrepend(apply_speed(0.0), $List$Empty$const),
        ),
      ),
    ];
  } else if (msg instanceof SelectDrawing) {
    let name = msg[0];
    let $ = name === $topology.drawing_option;
    if ($) {
      let _block;
      let $1 = $topology.find(model.selected);
      if ($1 instanceof Some) {
        let c = $1[0];
        _block = c;
      } else {
        _block = $topology.default_concept();
      }
      let concept = _block;
      return load_topology(
        model,
        concept,
        model.topo_dim,
        model.topo_metric,
        model.topo_case,
      );
    } else {
      let $1 = $data.find(model.library, name);
      if ($1 instanceof Ok) {
        let source = $1[0].source;
        return load_drawing(model, name, source);
      } else {
        return [model, $effect.none()];
      }
    }
  } else if (msg instanceof SelectTopology) {
    let name = msg[0];
    let $ = $topology.find(name);
    if ($ instanceof Some) {
      let concept = $[0];
      return load_topology(
        model,
        concept,
        model.topo_dim,
        model.topo_metric,
        model.topo_case,
      );
    } else {
      return [model, $effect.none()];
    }
  } else if (msg instanceof SetTopoDimension) {
    let dim = msg[0];
    let $ = reload_extension(
      new Model(
        model.source,
        model.code_open,
        model.shape_slider,
        model.speed,
        model.paused,
        model.library,
        model.selected,
        dim,
        model.topo_metric,
        model.topo_case,
        model.topo_center_x,
        model.topo_center_y,
        model.topo_center_z,
        model.topo_center_w,
        model.topo_yaw,
        model.topo_pitch,
        model.error,
      ),
    );
    let m = $[0];
    let e = $[1];
    return [
      m,
      $effect.batch(
        listPrepend(e, listPrepend(sync_view_controls(m), $List$Empty$const)),
      ),
    ];
  } else if (msg instanceof SetTopoMetric) {
    let metric = msg[0];
    let _block;
    let $ = $topology.find(model.selected);
    if ($ instanceof Some) {
      let concept = $[0];
      _block = $topology.clamp_metric(concept, metric);
    } else {
      _block = metric;
    }
    let metric$1 = _block;
    return reload_extension(
      new Model(
        model.source,
        model.code_open,
        model.shape_slider,
        model.speed,
        model.paused,
        model.library,
        model.selected,
        model.topo_dim,
        metric$1,
        model.topo_case,
        model.topo_center_x,
        model.topo_center_y,
        model.topo_center_z,
        model.topo_center_w,
        model.topo_yaw,
        model.topo_pitch,
        model.error,
      ),
    );
  } else if (msg instanceof SetTopoCase) {
    let value = msg[0];
    let _block;
    let $ = $topology.find(model.selected);
    if ($ instanceof Some) {
      let concept = $[0];
      let $1 = $topology.uses_set_dimension(concept);
      if ($1) {
        _block = $topology.clamp_cover_dim(value, model.topo_dim);
      } else {
        _block = value;
      }
    } else {
      _block = value;
    }
    let value$1 = _block;
    return refresh(
      new Model(
        model.source,
        model.code_open,
        model.shape_slider,
        model.speed,
        model.paused,
        model.library,
        model.selected,
        model.topo_dim,
        model.topo_metric,
        value$1,
        model.topo_center_x,
        model.topo_center_y,
        model.topo_center_z,
        model.topo_center_w,
        model.topo_yaw,
        model.topo_pitch,
        model.error,
      ),
      model.source,
      false,
    );
  } else if (msg instanceof TopoOrbit) {
    let dx = msg[0];
    let dy = msg[1];
    let $ = orbit_enabled(model);
    if ($) {
      let yaw = model.topo_yaw + $float.round(dx);
      let pitch = clamp_int(model.topo_pitch + $float.round(0.0 - dy), -80, 80);
      return refresh(
        new Model(
          model.source,
          model.code_open,
          model.shape_slider,
          model.speed,
          model.paused,
          model.library,
          model.selected,
          model.topo_dim,
          model.topo_metric,
          model.topo_case,
          model.topo_center_x,
          model.topo_center_y,
          model.topo_center_z,
          model.topo_center_w,
          yaw,
          pitch,
          model.error,
        ),
        model.source,
        false,
      );
    } else {
      return [model, $effect.none()];
    }
  } else if (msg instanceof TopoPan) {
    let dx = msg[0];
    let dy = msg[1];
    let dz = msg[2];
    let dw = msg[3];
    let $ = is_r_neighborhood(model);
    if ($) {
      let next = with_clamped_center(
        new Model(
          model.source,
          model.code_open,
          model.shape_slider,
          model.speed,
          model.paused,
          model.library,
          model.selected,
          model.topo_dim,
          model.topo_metric,
          model.topo_case,
          model.topo_center_x + $float.round(dx),
          model.topo_center_y + $float.round(dy),
          model.topo_center_z + $float.round(dz),
          model.topo_center_w + $float.round(dw),
          model.topo_yaw,
          model.topo_pitch,
          model.error,
        ),
      );
      return refresh(next, next.source, false);
    } else {
      return [model, $effect.none()];
    }
  } else if (msg instanceof TopoPick) {
    let x = msg[0];
    let y = msg[1];
    let z = msg[2];
    let w = msg[3];
    let $ = is_r_neighborhood(model);
    let $1 = model.topo_metric;
    if ($ && $1 instanceof $topology.Discrete) {
      let next = with_clamped_center(
        new Model(
          model.source,
          model.code_open,
          model.shape_slider,
          model.speed,
          model.paused,
          model.library,
          model.selected,
          model.topo_dim,
          model.topo_metric,
          model.topo_case,
          $float.round(x),
          $float.round(y),
          $float.round(z),
          $float.round(w),
          model.topo_yaw,
          model.topo_pitch,
          model.error,
        ),
      );
      return refresh(next, next.source, false);
    } else {
      return [model, $effect.none()];
    }
  } else if (msg instanceof TopoZoomIn) {
    return [
      model,
      $effect.from(
        (_) => {
          let $ = $render.zoom_by(1.15);
          
          return undefined;
        },
      ),
    ];
  } else if (msg instanceof TopoZoomOut) {
    return [
      model,
      $effect.from(
        (_) => {
          let $ = $render.zoom_by(0.87);
          
          return undefined;
        },
      ),
    ];
  } else if (msg instanceof TopoResetView) {
    let next = new Model(
      model.source,
      model.code_open,
      model.shape_slider,
      model.speed,
      model.paused,
      model.library,
      model.selected,
      model.topo_dim,
      model.topo_metric,
      model.topo_case,
      0,
      0,
      0,
      0,
      20,
      -12,
      model.error,
    );
    let $ = refresh(next, next.source, false);
    let m = $[0];
    let e = $[1];
    return [
      m,
      $effect.batch(
        listPrepend(
          e,
          listPrepend(
            $effect.from(
              (_) => {
                let $1 = $render.reset_view_zoom();
                
                return undefined;
              },
            ),
            $List$Empty$const,
          ),
        ),
      ),
    ];
  } else if (msg instanceof NewDrawing) {
    let $ = $data.prompt_new_name(model.library);
    if ($ instanceof Ok) {
      let name = $[0];
      let library = $data.upsert(model.library, name, blank_drawing);
      return load_drawing(
        new Model(
          model.source,
          model.code_open,
          model.shape_slider,
          model.speed,
          model.paused,
          library,
          model.selected,
          model.topo_dim,
          model.topo_metric,
          model.topo_case,
          model.topo_center_x,
          model.topo_center_y,
          model.topo_center_z,
          model.topo_center_w,
          model.topo_yaw,
          model.topo_pitch,
          model.error,
        ),
        name,
        blank_drawing,
      );
    } else {
      return [model, $effect.none()];
    }
  } else {
    return [
      new Model(
        model.source,
        model.code_open,
        model.shape_slider,
        model.speed,
        model.paused,
        model.library,
        model.selected,
        model.topo_dim,
        model.topo_metric,
        model.topo_case,
        model.topo_center_x,
        model.topo_center_y,
        model.topo_center_z,
        model.topo_center_w,
        model.topo_yaw,
        model.topo_pitch,
        Option$None$const,
      ),
      $effect.none(),
    ];
  }
}

function view_interaction_blurb(model) {
  let $ = is_r_neighborhood(model);
  if ($) {
    let $1 = model.topo_metric;
    let $2 = model.topo_dim;
    if ($1 instanceof $topology.Discrete) {
      if ($2 instanceof $topology.Dim2) {
        return "click a point to choose x · scroll to zoom";
      } else {
        return "click a point to choose x · drag elsewhere to orbit · scroll to zoom";
      }
    } else if ($2 instanceof $topology.Dim2) {
      return "drag to move center · scroll to zoom";
    } else {
      return "drag near ball to move · drag elsewhere to orbit · scroll to zoom";
    }
  } else {
    let $1 = $topology.find(model.selected);
    if ($1 instanceof Some) {
      let concept = $1[0];
      return $topology.dimension_blurb_for(concept, model.topo_dim);
    } else {
      return $topology.dimension_blurb(model.topo_dim);
    }
  }
}

function color_swatch(color, label) {
  return $html.span(
    listPrepend($attr.class$("topo-swatch"), $List$Empty$const),
    listPrepend(
      $html.span(
        listPrepend(
          $attr.class$("topo-swatch-chip"),
          listPrepend($attr.style("background", color), $List$Empty$const),
        ),
        $List$Empty$const,
      ),
      listPrepend(
        $html.span(
          listPrepend($attr.class$("topo-swatch-label"), $List$Empty$const),
          listPrepend($html.text(label), $List$Empty$const),
        ),
        $List$Empty$const,
      ),
    ),
  );
}

function extension_caption(kicker, title, blurb, legend) {
  return $html.details(
    listPrepend($attr.class$("topo-caption"), $List$Empty$const),
    listPrepend(
      $html.summary(
        listPrepend($attr.class$("topo-caption-summary"), $List$Empty$const),
        listPrepend(
          $html.span(
            listPrepend($attr.class$("topo-caption-kicker"), $List$Empty$const),
            listPrepend($html.text(kicker), $List$Empty$const),
          ),
          listPrepend(
            $html.strong(
              listPrepend($attr.class$("topo-caption-title"), $List$Empty$const),
              listPrepend($html.text(title), $List$Empty$const),
            ),
            $List$Empty$const,
          ),
        ),
      ),
      listPrepend(
        $html.div(
          listPrepend($attr.class$("topo-caption-body"), $List$Empty$const),
          listPrepend(
            $html.p(
              listPrepend($attr.class$("topo-caption-blurb"), $List$Empty$const),
              listPrepend($html.text(blurb), $List$Empty$const),
            ),
            listPrepend(
              $html.ul(
                listPrepend($attr.class$("topo-legend"), $List$Empty$const),
                $list.map(
                  legend,
                  (entry) => {
                    let sym = entry[0];
                    let mean = entry[1];
                    return $html.li(
                      listPrepend(
                        $attr.class$("topo-legend-row"),
                        $List$Empty$const,
                      ),
                      listPrepend(
                        $html.code(
                          listPrepend(
                            $attr.class$("topo-legend-sym"),
                            $List$Empty$const,
                          ),
                          listPrepend($html.text(sym), $List$Empty$const),
                        ),
                        listPrepend(
                          $html.span(
                            listPrepend(
                              $attr.class$("topo-legend-mean"),
                              $List$Empty$const,
                            ),
                            listPrepend($html.text(mean), $List$Empty$const),
                          ),
                          $List$Empty$const,
                        ),
                      ),
                    );
                  },
                ),
              ),
              listPrepend(
                $html.div(
                  listPrepend($attr.class$("topo-swatches"), $List$Empty$const),
                  listPrepend(
                    color_swatch("#7a8aaa", "m / w−"),
                    listPrepend(
                      color_swatch("#8ec8ff", "w+ cube"),
                      listPrepend(
                        color_swatch("#f0a05a", "u open"),
                        listPrepend(
                          color_swatch("#6ec8e0", "labels"),
                          listPrepend(
                            color_swatch("#ff7a9a", "marks"),
                            listPrepend(
                              color_swatch("#9ddb7a", "paths"),
                              listPrepend(
                                color_swatch("#d4a0ff", "k sets"),
                                $List$Empty$const,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                $List$Empty$const,
              ),
            ),
          ),
        ),
        $List$Empty$const,
      ),
    ),
  );
}

function view_topology_caption(model) {
  let $ = $topology.find(model.selected);
  if ($ instanceof Some) {
    let concept = $[0];
    return extension_caption(
      (("point-set topology · " + $topology.metric_blurb(model.topo_metric)) + " · ") + view_interaction_blurb(
        model,
      ),
      concept.title,
      concept.blurb,
      $list.map(concept.legend, (e) => { return [e.symbol, e.meaning]; }),
    );
  } else {
    return $element.none();
  }
}

function view_error_toast(model) {
  let $ = model.error;
  if ($ instanceof Some) {
    let msg = $[0];
    return $html.div(
      listPrepend(
        $attr.class$("error-toast"),
        listPrepend($attr.role("alert"), $List$Empty$const),
      ),
      listPrepend(
        $html.div(
          listPrepend($attr.class$("error-toast-body"), $List$Empty$const),
          listPrepend(
            $html.strong(
              listPrepend($attr.class$("error-toast-title"), $List$Empty$const),
              listPrepend($html.text("error"), $List$Empty$const),
            ),
            listPrepend(
              $html.p(
                listPrepend($attr.class$("error-toast-msg"), $List$Empty$const),
                listPrepend($html.text(msg), $List$Empty$const),
              ),
              $List$Empty$const,
            ),
          ),
        ),
        listPrepend(
          $html.button(
            listPrepend(
              $attr.class$("error-toast-close"),
              listPrepend(
                $attr.attribute("title", "dismiss"),
                listPrepend(
                  $attr.attribute("aria-label", "dismiss error"),
                  listPrepend(
                    $event.on_click(Msg$DismissError$const),
                    $List$Empty$const,
                  ),
                ),
              ),
            ),
            listPrepend($html.text("×"), $List$Empty$const),
          ),
          $List$Empty$const,
        ),
      ),
    );
  } else {
    return $element.none();
  }
}

function view_speed_slider(model) {
  let percent = $float.round(model.speed * 100.0);
  return $html.label(
    listPrepend($attr.class$("control"), $List$Empty$const),
    listPrepend(
      $html.span(
        listPrepend($attr.class$("control-label"), $List$Empty$const),
        listPrepend(
          $html.text(("speed " + $int.to_string(percent)) + "%"),
          $List$Empty$const,
        ),
      ),
      listPrepend(
        $html.input(
          listPrepend(
            $attr.type_("range"),
            listPrepend(
              $attr.min("-200"),
              listPrepend(
                $attr.max("200"),
                listPrepend(
                  $attr.step("5"),
                  listPrepend(
                    $attr.value($int.to_string(percent)),
                    listPrepend(
                      $attr.attribute("data-test-id", "speed-slider"),
                      listPrepend(
                        $event.on_input(
                          (raw) => {
                            let pct = $result.unwrap($int.parse(raw), percent);
                            return new SetSpeed($int.to_float(pct) / 100.0);
                          },
                        ),
                        $List$Empty$const,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        $List$Empty$const,
      ),
    ),
  );
}

function view_zoom_controls(model) {
  let _block;
  let $ = is_r_neighborhood(model);
  if ($) {
    let $1 = orbit_enabled(model);
    if ($1) {
      _block = "view · drag near ball to move · drag to orbit · scroll zoom";
    } else {
      _block = "view · drag move · scroll zoom";
    }
  } else {
    let $1 = orbit_enabled(model);
    if ($1) {
      _block = "view · drag orbit · scroll zoom";
    } else {
      _block = "view · scroll zoom";
    }
  }
  let hint = _block;
  return $html.div(
    listPrepend($attr.class$("control view-zoom"), $List$Empty$const),
    listPrepend(
      $html.span(
        listPrepend($attr.class$("control-label"), $List$Empty$const),
        listPrepend($html.text(hint), $List$Empty$const),
      ),
      listPrepend(
        $html.div(
          listPrepend($attr.class$("zoom-btns"), $List$Empty$const),
          listPrepend(
            $html.button(
              listPrepend(
                $attr.class$("icon-btn"),
                listPrepend(
                  $attr.attribute("title", "zoom out"),
                  listPrepend(
                    $attr.attribute("data-test-id", "topo-zoom-out"),
                    listPrepend(
                      $event.on_click(Msg$TopoZoomOut$const),
                      $List$Empty$const,
                    ),
                  ),
                ),
              ),
              listPrepend($html.text("−"), $List$Empty$const),
            ),
            listPrepend(
              $html.button(
                listPrepend(
                  $attr.class$("icon-btn"),
                  listPrepend(
                    $attr.attribute("title", "zoom in"),
                    listPrepend(
                      $attr.attribute("data-test-id", "topo-zoom-in"),
                      listPrepend(
                        $event.on_click(Msg$TopoZoomIn$const),
                        $List$Empty$const,
                      ),
                    ),
                  ),
                ),
                listPrepend($html.text("+"), $List$Empty$const),
              ),
              listPrepend(
                $html.button(
                  listPrepend(
                    $attr.class$("icon-btn"),
                    listPrepend(
                      $attr.attribute("title", "reset view"),
                      listPrepend(
                        $attr.attribute("data-test-id", "topo-reset-view"),
                        listPrepend(
                          $event.on_click(Msg$TopoResetView$const),
                          $List$Empty$const,
                        ),
                      ),
                    ),
                  ),
                  listPrepend($html.text("⟲"), $List$Empty$const),
                ),
                $List$Empty$const,
              ),
            ),
          ),
        ),
        $List$Empty$const,
      ),
    ),
  );
}

function view_case_slider(model) {
  let _block;
  let $ = $topology.find(model.selected);
  if ($ instanceof Some) {
    let concept = $[0];
    let $1 = $topology.uses_center_drag(concept);
    if ($1) {
      _block = Option$None$const;
    } else {
      let $2 = $topology.shows_case_slider(concept, model.topo_metric);
      if ($2) {
        _block = new Some(concept);
      } else {
        _block = Option$None$const;
      }
    }
  } else {
    _block = $;
  }
  let label = _block;
  if (label instanceof Some) {
    let concept = label[0];
    let _block$1;
    let $2 = $topology.uses_set_dimension(concept);
    if ($2) {
      let max = $topology.cover_dim_max(model.topo_dim);
      _block$1 = [
        $topology.clamp_cover_dim(model.topo_case, model.topo_dim),
        max,
      ];
    } else {
      _block$1 = [model.topo_case, 100];
    }
    let $1 = _block$1;
    let case_val = $1[0];
    let case_max = $1[1];
    return $html.label(
      listPrepend($attr.class$("control"), $List$Empty$const),
      listPrepend(
        $html.span(
          listPrepend($attr.class$("control-label"), $List$Empty$const),
          listPrepend(
            $html.text((concept.case_label + " ") + $int.to_string(case_val)),
            $List$Empty$const,
          ),
        ),
        listPrepend(
          $html.input(
            listPrepend(
              $attr.type_("range"),
              listPrepend(
                $attr.min("0"),
                listPrepend(
                  $attr.max($int.to_string(case_max)),
                  listPrepend(
                    $attr.step("1"),
                    listPrepend(
                      $attr.value($int.to_string(case_val)),
                      listPrepend(
                        $attr.attribute("data-test-id", "topology-case-slider"),
                        listPrepend(
                          $event.on_input(
                            (raw) => {
                              return new SetTopoCase(
                                $result.unwrap($int.parse(raw), model.topo_case),
                              );
                            },
                          ),
                          $List$Empty$const,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          $List$Empty$const,
        ),
      ),
    );
  } else {
    return $element.none();
  }
}

function view_shape_slider(label, model, min, max) {
  return $html.label(
    listPrepend($attr.class$("control"), $List$Empty$const),
    listPrepend(
      $html.span(
        listPrepend($attr.class$("control-label"), $List$Empty$const),
        listPrepend($html.text(label), $List$Empty$const),
      ),
      listPrepend(
        $html.input(
          listPrepend(
            $attr.type_("range"),
            listPrepend(
              $attr.min($int.to_string(min)),
              listPrepend(
                $attr.max($int.to_string(max)),
                listPrepend(
                  $attr.step("1"),
                  listPrepend(
                    $attr.value($int.to_string(model.shape_slider)),
                    listPrepend(
                      $attr.attribute("data-test-id", "shape-slider"),
                      listPrepend(
                        $event.on_input(
                          (raw) => {
                            return new SetShapeSlider(
                              $result.unwrap(
                                $int.parse(raw),
                                model.shape_slider,
                              ),
                            );
                          },
                        ),
                        $List$Empty$const,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        $List$Empty$const,
      ),
    ),
  );
}

function view_shape_switch(model, off_label, on_label) {
  let on = model.shape_slider >= 50;
  return $html.div(
    listPrepend($attr.class$("control shape-switch"), $List$Empty$const),
    listPrepend(
      $html.span(
        listPrepend($attr.class$("control-label"), $List$Empty$const),
        listPrepend(
          $html.text(
            (() => {
              if (on) {
                return on_label;
              } else {
                return off_label;
              }
            })(),
          ),
          $List$Empty$const,
        ),
      ),
      listPrepend(
        $html.div(
          listPrepend($attr.class$("switch-row"), $List$Empty$const),
          listPrepend(
            $html.span(
              listPrepend(
                $attr.class$(
                  (() => {
                    if (on) {
                      return "switch-side";
                    } else {
                      return "switch-side switch-side-active";
                    }
                  })(),
                ),
                $List$Empty$const,
              ),
              listPrepend($html.text(off_label), $List$Empty$const),
            ),
            listPrepend(
              $html.label(
                listPrepend(
                  $attr.class$(
                    (() => {
                      if (on) {
                        return "switch switch-on";
                      } else {
                        return "switch";
                      }
                    })(),
                  ),
                  listPrepend(
                    $attr.attribute(
                      "title",
                      (() => {
                        if (on) {
                          return on_label;
                        } else {
                          return off_label;
                        }
                      })(),
                    ),
                    $List$Empty$const,
                  ),
                ),
                listPrepend(
                  $html.input(
                    listPrepend(
                      $attr.type_("checkbox"),
                      listPrepend(
                        $attr.class$("switch-input"),
                        listPrepend(
                          $attr.checked(on),
                          listPrepend(
                            $attr.attribute("data-test-id", "shape-switch"),
                            listPrepend(
                              $attr.attribute(
                                "aria-label",
                                (on_label + " / ") + off_label,
                              ),
                              listPrepend(
                                $event.on_check(
                                  (checked) => {
                                    return new SetShapeSlider(
                                      (() => {
                                        if (checked) {
                                          return 100;
                                        } else {
                                          return 0;
                                        }
                                      })(),
                                    );
                                  },
                                ),
                                $List$Empty$const,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  listPrepend(
                    $html.span(
                      listPrepend(
                        $attr.class$("switch-track"),
                        $List$Empty$const,
                      ),
                      listPrepend(
                        $html.span(
                          listPrepend(
                            $attr.class$("switch-thumb"),
                            $List$Empty$const,
                          ),
                          $List$Empty$const,
                        ),
                        $List$Empty$const,
                      ),
                    ),
                    $List$Empty$const,
                  ),
                ),
              ),
              listPrepend(
                $html.span(
                  listPrepend(
                    $attr.class$(
                      (() => {
                        if (on) {
                          return "switch-side switch-side-active";
                        } else {
                          return "switch-side";
                        }
                      })(),
                    ),
                    $List$Empty$const,
                  ),
                  listPrepend($html.text(on_label), $List$Empty$const),
                ),
                $List$Empty$const,
              ),
            ),
          ),
        ),
        $List$Empty$const,
      ),
    ),
  );
}

function active_shape_control(model) {
  let $ = $topology.find(model.selected);
  if ($ instanceof Some) {
    let concept = $[0];
    return new Some($topology.shape_control(concept, model.topo_metric));
  } else {
    return $;
  }
}

function view_shape_control(model) {
  let $ = active_shape_control(model);
  if ($ instanceof Some) {
    let $1 = $[0];
    if ($1 instanceof $topology.Continuous) {
      let label = $1.label;
      let _block;
      let $3 = $topology.find(model.selected);
      if ($3 instanceof Some) {
        let concept = $3[0];
        _block = $topology.shape_slider_bounds(concept, model.topo_metric);
      } else {
        _block = [0, 100];
      }
      let $2 = _block;
      let lo = $2[0];
      let hi = $2[1];
      let _block$1;
      let $4 = $topology.find(model.selected);
      if ($4 instanceof Some) {
        let concept = $4[0];
        let $5 = concept.name;
        let $6 = model.topo_metric;
        if ($6 instanceof $topology.Discrete && $5 === "topo_open_cover") {
          _block$1 = model.shape_slider * model.shape_slider;
        } else {
          _block$1 = model.shape_slider;
        }
      } else {
        _block$1 = model.shape_slider;
      }
      let shown = _block$1;
      return view_shape_slider(
        (label + " ") + $int.to_string(shown),
        model,
        lo,
        hi,
      );
    } else if ($1 instanceof $topology.Binary) {
      let off_label = $1.off_label;
      let on_label = $1.on_label;
      return view_shape_switch(model, off_label, on_label);
    } else {
      return $element.none();
    }
  } else {
    return view_shape_slider(
      "shape " + $int.to_string(model.shape_slider),
      model,
      0,
      100,
    );
  }
}

function view_dim_select(model) {
  let dim_options = $list.map(
    listPrepend(
      $topology.Dimension$Dim2$const,
      listPrepend(
        $topology.Dimension$Dim3$const,
        listPrepend($topology.Dimension$Dim4$const, $List$Empty$const),
      ),
    ),
    (dim) => {
      let _block;
      let $ = $topology.find(model.selected);
      if ($ instanceof Some) {
        let concept = $[0];
        _block = $topology.dimension_label_for(concept, dim);
      } else {
        _block = $topology.dimension_label(dim);
      }
      let label = _block;
      return $html.option(
        listPrepend(
          $attr.value($topology.dimension_value(dim)),
          listPrepend(
            $attr.selected(isEqual(dim, model.topo_dim)),
            $List$Empty$const,
          ),
        ),
        label,
      );
    },
  );
  return $html.label(
    listPrepend($attr.class$("control"), $List$Empty$const),
    listPrepend(
      $html.span(
        listPrepend($attr.class$("control-label"), $List$Empty$const),
        listPrepend($html.text("dimension"), $List$Empty$const),
      ),
      listPrepend(
        $html.select(
          listPrepend(
            $attr.attribute("data-test-id", "topology-dimension"),
            listPrepend(
              $attr.attribute("title", "ambient dimension"),
              listPrepend(
                $event.on_input(
                  (raw) => {
                    return new SetTopoDimension($topology.parse_dimension(raw));
                  },
                ),
                $List$Empty$const,
              ),
            ),
          ),
          dim_options,
        ),
        $List$Empty$const,
      ),
    ),
  );
}

function view_extension_select(model) {
  let $ = $topology.find(model.selected);
  if ($ instanceof Some) {
    let concept = $[0];
    let concept_options = $list.map(
      $topology.concepts,
      (c) => {
        return $html.option(
          listPrepend(
            $attr.value(c.name),
            listPrepend(
              $attr.selected(c.name === model.selected),
              $List$Empty$const,
            ),
          ),
          c.title,
        );
      },
    );
    let metric_options = $list.map(
      $topology.metrics_for(concept),
      (metric) => {
        return $html.option(
          listPrepend(
            $attr.value($topology.metric_value(metric)),
            listPrepend(
              $attr.selected(isEqual(metric, model.topo_metric)),
              $List$Empty$const,
            ),
          ),
          $topology.metric_label(metric),
        );
      },
    );
    return listPrepend(
      $html.label(
        listPrepend($attr.class$("control"), $List$Empty$const),
        listPrepend(
          $html.span(
            listPrepend($attr.class$("control-label"), $List$Empty$const),
            listPrepend($html.text("concept"), $List$Empty$const),
          ),
          listPrepend(
            $html.select(
              listPrepend(
                $attr.attribute("data-test-id", "topology-select"),
                listPrepend(
                  $attr.attribute("title", "point-set topology concept"),
                  listPrepend(
                    $event.on_input(
                      (var0) => { return new SelectTopology(var0); },
                    ),
                    $List$Empty$const,
                  ),
                ),
              ),
              concept_options,
            ),
            $List$Empty$const,
          ),
        ),
      ),
      listPrepend(
        $html.label(
          listPrepend($attr.class$("control"), $List$Empty$const),
          listPrepend(
            $html.span(
              listPrepend($attr.class$("control-label"), $List$Empty$const),
              listPrepend($html.text("metric"), $List$Empty$const),
            ),
            listPrepend(
              $html.select(
                listPrepend(
                  $attr.attribute("data-test-id", "topology-metric"),
                  listPrepend(
                    $attr.attribute("title", "metric on M"),
                    listPrepend(
                      $event.on_input(
                        (raw) => {
                          return new SetTopoMetric($topology.parse_metric(raw));
                        },
                      ),
                      $List$Empty$const,
                    ),
                  ),
                ),
                metric_options,
              ),
              $List$Empty$const,
            ),
          ),
        ),
        listPrepend(view_dim_select(model), $List$Empty$const),
      ),
    );
  } else {
    return $List$Empty$const;
  }
}

function view_drawing_select(model) {
  let in_topology = $topology.is_concept(model.selected);
  let regular = $list.filter(
    model.library,
    (drawing) => { return !is_extension(drawing.name); },
  );
  let options = $list.append(
    $list.map(
      regular,
      (drawing) => {
        return $html.option(
          listPrepend(
            $attr.value(drawing.name),
            listPrepend(
              $attr.selected(!in_topology && (drawing.name === model.selected)),
              $List$Empty$const,
            ),
          ),
          drawing.name,
        );
      },
    ),
    listPrepend(
      $html.option(
        listPrepend(
          $attr.value($topology.drawing_option),
          listPrepend($attr.selected(in_topology), $List$Empty$const),
        ),
        "point-set topology",
      ),
      $List$Empty$const,
    ),
  );
  return $html.label(
    listPrepend($attr.class$("control"), $List$Empty$const),
    listPrepend(
      $html.span(
        listPrepend($attr.class$("control-label"), $List$Empty$const),
        listPrepend($html.text("drawing"), $List$Empty$const),
      ),
      listPrepend(
        $html.div(
          listPrepend($attr.class$("drawing-picker"), $List$Empty$const),
          listPrepend(
            $html.select(
              listPrepend(
                $attr.attribute("data-test-id", "drawing-select"),
                listPrepend(
                  $event.on_input((var0) => { return new SelectDrawing(var0); }),
                  $List$Empty$const,
                ),
              ),
              options,
            ),
            listPrepend(
              $html.button(
                listPrepend(
                  $attr.class$("icon-btn"),
                  listPrepend(
                    $attr.attribute("title", "new drawing"),
                    listPrepend(
                      $event.on_click(Msg$NewDrawing$const),
                      $List$Empty$const,
                    ),
                  ),
                ),
                listPrepend($html.text("+"), $List$Empty$const),
              ),
              $List$Empty$const,
            ),
          ),
        ),
        $List$Empty$const,
      ),
    ),
  );
}

function view_controls(model) {
  return $html.div(
    listPrepend($attr.class$("controls"), $List$Empty$const),
    $list.append(
      listPrepend(view_drawing_select(model), $List$Empty$const),
      $list.append(
        view_extension_select(model),
        listPrepend(
          view_shape_control(model),
          listPrepend(
            view_case_slider(model),
            listPrepend(
              view_zoom_controls(model),
              listPrepend(
                view_speed_slider(model),
                listPrepend(
                  $html.div(
                    listPrepend(
                      $attr.class$("playback-btns"),
                      $List$Empty$const,
                    ),
                    listPrepend(
                      $html.button(
                        listPrepend(
                          $attr.class$(
                            (() => {
                              let $ = model.paused;
                              if ($) {
                                return "icon-btn";
                              } else {
                                return "icon-btn icon-btn-active";
                              }
                            })(),
                          ),
                          listPrepend(
                            $attr.attribute("title", "play"),
                            listPrepend(
                              $event.on_click(Msg$Play$const),
                              $List$Empty$const,
                            ),
                          ),
                        ),
                        listPrepend($html.text("▶"), $List$Empty$const),
                      ),
                      listPrepend(
                        $html.button(
                          listPrepend(
                            $attr.class$(
                              (() => {
                                let $ = model.paused;
                                if ($) {
                                  return "icon-btn icon-btn-active";
                                } else {
                                  return "icon-btn";
                                }
                              })(),
                            ),
                            listPrepend(
                              $attr.attribute("title", "pause"),
                              listPrepend(
                                $event.on_click(Msg$Pause$const),
                                $List$Empty$const,
                              ),
                            ),
                          ),
                          listPrepend($html.text("⏸"), $List$Empty$const),
                        ),
                        listPrepend(
                          $html.button(
                            listPrepend(
                              $attr.class$("icon-btn"),
                              listPrepend(
                                $attr.attribute(
                                  "title",
                                  "restart (paused until play)",
                                ),
                                listPrepend(
                                  $event.on_click(Msg$Restart$const),
                                  $List$Empty$const,
                                ),
                              ),
                            ),
                            listPrepend($html.text("↻"), $List$Empty$const),
                          ),
                          $List$Empty$const,
                        ),
                      ),
                    ),
                  ),
                  $List$Empty$const,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

function view_reveal_code(model) {
  let $ = model.code_open;
  if ($) {
    return $element.none();
  } else {
    return $html.button(
      listPrepend(
        $attr.class$("icon-btn reveal-code"),
        listPrepend(
          $attr.attribute("title", "show code"),
          listPrepend($event.on_click(Msg$ToggleCode$const), $List$Empty$const),
        ),
      ),
      listPrepend($html.text("⟩"), $List$Empty$const),
    );
  }
}

function view_anim(model) {
  return $html.div(
    listPrepend($attr.class$("canvas-area"), $List$Empty$const),
    listPrepend(
      view_reveal_code(model),
      listPrepend(
        view_controls(model),
        listPrepend(
          $html.div(
            listPrepend($attr.class$("canvas-stage"), $List$Empty$const),
            listPrepend(
              $html.canvas(
                listPrepend(
                  $attr.id("animation-canvas"),
                  listPrepend($attr.class$("canvas"), $List$Empty$const),
                ),
              ),
              listPrepend(view_error_toast(model), $List$Empty$const),
            ),
          ),
          listPrepend(view_topology_caption(model), $List$Empty$const),
        ),
      ),
    ),
  );
}

export function view(model) {
  let _block;
  let $ = model.code_open;
  if ($) {
    _block = "app";
  } else {
    _block = "app code-hidden";
  }
  let app_class = _block;
  return $html.div(
    listPrepend($attr.class$(app_class), $List$Empty$const),
    listPrepend(
      $html.div(
        listPrepend($attr.class$("code-col"), $List$Empty$const),
        listPrepend($editor.view_panel(Msg$ToggleCode$const), $List$Empty$const),
      ),
      listPrepend(view_anim(model), $List$Empty$const),
    ),
  );
}

export function main() {
  let app = $lustre.application(init, update, view);
  let $ = $lustre.start(app, "#app", undefined);
  if (!($ instanceof Ok)) {
    throw makeError(
      "let_assert",
      FILEPATH,
      "app",
      1266,
      "main",
      "Pattern match failed, no pattern matched the value.",
      {
        value: $,
        start: 36447,
        end: 36496,
        pattern_start: 36458,
        pattern_end: 36463
      }
    )
  }
  return undefined;
}
