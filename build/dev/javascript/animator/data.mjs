//# sourceMappingURL=data.mjs.map
import * as $json from "../gleam_json/gleam/json.mjs";
import * as $decode from "../gleam_stdlib/gleam/dynamic/decode.mjs";
import * as $list from "../gleam_stdlib/gleam/list.mjs";
import * as $result from "../gleam_stdlib/gleam/result.mjs";
import * as $string from "../gleam_stdlib/gleam/string.mjs";
import {
  storageGet as storage_get,
  storageSet as storage_set,
  promptDrawingName as prompt_drawing_name,
} from "./data_ffi.mjs";
import * as $examples from "./examples.mjs";
import {
  Ok,
  Error,
  Empty as $Empty,
  List$Empty$const as $List$Empty$const,
  prepend as listPrepend,
  CustomType as $CustomType,
} from "./gleam.mjs";
import * as $topology from "./topology.mjs";

export { prompt_drawing_name, storage_get, storage_set };

export class Drawing extends $CustomType {
  constructor(name, source) {
    super();
    this.name = name;
    this.source = source;
  }
}
export const Drawing$Drawing = (name, source) => new Drawing(name, source);
export const Drawing$isDrawing = (value) => value instanceof Drawing;
export const Drawing$Drawing$name = (value) => value.name;
export const Drawing$Drawing$0 = (value) => value.name;
export const Drawing$Drawing$source = (value) => value.source;
export const Drawing$Drawing$1 = (value) => value.source;

const library_key = "animator-library";

const selected_key = "animator-selected";

function encode_drawing(drawing) {
  return $json.object(
    listPrepend(
      ["name", $json.string(drawing.name)],
      listPrepend(["source", $json.string(drawing.source)], $List$Empty$const),
    ),
  );
}

function encode_library(drawings) {
  let _pipe = $json.array(drawings, encode_drawing);
  return $json.to_string(_pipe);
}

/**
 * Write the full library to localStorage so a refresh restores it.
 */
export function save_library(drawings) {
  return storage_set(library_key, encode_library(drawings));
}

function seed_library() {
  let drawings = $list.map(
    $examples.all(),
    (entry) => {
      let name = entry[0];
      let source = entry[1];
      return new Drawing(name, source);
    },
  );
  save_library(drawings);
  return drawings;
}

/**
 * Replace the source of an existing drawing, or append it if the name is new.
 */
export function upsert(drawings, name, source) {
  let $ = $list.any(drawings, (d) => { return d.name === name; });
  if ($) {
    return $list.map(
      drawings,
      (d) => {
        let $1 = d.name === name;
        if ($1) {
          return new Drawing(name, source);
        } else {
          return d;
        }
      },
    );
  } else {
    return $list.append(
      drawings,
      listPrepend(new Drawing(name, source), $List$Empty$const),
    );
  }
}

function live_extension_names() {
  return $list.map(
    $topology.library_entries(),
    (entry) => {
      let name = entry[0];
      return name;
    },
  );
}

function purge_stale_extensions(drawings) {
  let live = live_extension_names();
  return $list.filter(
    drawings,
    (drawing) => {
      let $ = $string.starts_with(drawing.name, "topo_") || $string.starts_with(
        drawing.name,
        "fs_",
      );
      if ($) {
        return $list.contains(live, drawing.name);
      } else {
        return true;
      }
    },
  );
}

function merge_extensions(drawings) {
  let drawings$1 = purge_stale_extensions(drawings);
  let merged = $list.fold(
    $topology.library_entries(),
    drawings$1,
    (acc, entry) => {
      let name = entry[0];
      let source = entry[1];
      return upsert(acc, name, source);
    },
  );
  save_library(merged);
  return merged;
}

function drawing_decoder() {
  return $decode.field(
    "name",
    $decode.string,
    (name) => {
      return $decode.field(
        "source",
        $decode.string,
        (source) => { return $decode.success(new Drawing(name, source)); },
      );
    },
  );
}

function decode_library(raw) {
  let _pipe = $json.parse(raw, $decode.list(drawing_decoder()));
  return $result.replace_error(_pipe, undefined);
}

/**
 * Load the drawing library from localStorage. If nothing is stored yet (or the
 * stored JSON is unreadable), seed with the built-in examples and save them so
 * a refresh keeps the same set. Topology concept drawings are merged in so
 * existing saved libraries still pick up new visualizations.
 */
export function load_library() {
  let $ = storage_get(library_key);
  if ($ instanceof Ok) {
    let raw = $[0];
    let $1 = decode_library(raw);
    if ($1 instanceof Ok) {
      let $2 = $1[0];
      if ($2 instanceof $Empty) {
        return seed_library();
      } else {
        let drawings = $2;
        return merge_extensions(drawings);
      }
    } else {
      return seed_library();
    }
  } else {
    return seed_library();
  }
}

/**
 * The name of the drawing that was selected last, if one was saved.
 */
export function load_selected() {
  return storage_get(selected_key);
}

/**
 * Remember which drawing is selected across refreshes.
 */
export function save_selected(name) {
  return storage_set(selected_key, name);
}

/**
 * Look up a drawing by name.
 */
export function find(drawings, name) {
  return $list.find(drawings, (d) => { return d.name === name; });
}

/**
 * Ask for a new drawing name that is non-empty and not already used.
 * Returns Error(Nil) if the user cancels or leaves the name blank.
 */
export function prompt_new_name(drawings) {
  let name = $string.trim(prompt_drawing_name());
  let $ = (name === "") || $list.any(
    drawings,
    (d) => { return d.name === name; },
  );
  if ($) {
    return new Error(undefined);
  } else {
    return new Ok(name);
  }
}
