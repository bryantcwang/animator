//// The library of saved drawings. A drawing is a name and the source of its draw
//// function.

import examples
import gleam/dynamic/decode
import gleam/json
import gleam/list
import gleam/result
import gleam/string
import topology

/// One drawing in the library: its display name and draw-function source.
pub type Drawing {
  Drawing(name: String, source: String)
}

const library_key = "animator-library"

const selected_key = "animator-selected"

// ── localStorage (data_ffi.mjs) ───────────────────────────────────────────────

/// The string stored in localStorage under key, or an Error if there isn't one.
@external(javascript, "./data_ffi.mjs", "storageGet")
pub fn storage_get(key: String) -> Result(String, Nil)

/// Store value in localStorage under key, replacing anything already there. If that
/// isn't possible, this logs the reason to the browser console.
@external(javascript, "./data_ffi.mjs", "storageSet")
pub fn storage_set(key: String, value: String) -> Nil

// ── The new-drawing prompt (data_ffi.mjs) ─────────────────────────────────────

/// Prompt the user to name a new drawing; "" (empty string) means they
/// cancelled or left it blank.
@external(javascript, "./data_ffi.mjs", "promptDrawingName")
pub fn prompt_drawing_name() -> String

// ── Library persistence ───────────────────────────────────────────────────────

/// Load the drawing library from localStorage. If nothing is stored yet (or the
/// stored JSON is unreadable), seed with the built-in examples and save them so
/// a refresh keeps the same set. Topology concept drawings are merged in so
/// existing saved libraries still pick up new visualizations.
pub fn load_library() -> List(Drawing) {
  case storage_get(library_key) {
    Ok(raw) ->
      case decode_library(raw) {
        Ok([]) -> seed_library()
        Ok(drawings) -> merge_extensions(drawings)
        Error(Nil) -> seed_library()
      }
    Error(Nil) -> seed_library()
  }
}

/// Write the full library to localStorage so a refresh restores it.
pub fn save_library(drawings: List(Drawing)) -> Nil {
  storage_set(library_key, encode_library(drawings))
}

/// The name of the drawing that was selected last, if one was saved.
pub fn load_selected() -> Result(String, Nil) {
  storage_get(selected_key)
}

/// Remember which drawing is selected across refreshes.
pub fn save_selected(name: String) -> Nil {
  storage_set(selected_key, name)
}

/// Look up a drawing by name.
pub fn find(drawings: List(Drawing), name: String) -> Result(Drawing, Nil) {
  list.find(drawings, fn(d) { d.name == name })
}

/// Replace the source of an existing drawing, or append it if the name is new.
pub fn upsert(
  drawings: List(Drawing),
  name: String,
  source: String,
) -> List(Drawing) {
  case list.any(drawings, fn(d) { d.name == name }) {
    True ->
      list.map(drawings, fn(d) {
        case d.name == name {
          True -> Drawing(name, source)
          False -> d
        }
      })
    False -> list.append(drawings, [Drawing(name, source)])
  }
}

/// Ask for a new drawing name that is non-empty and not already used.
/// Returns Error(Nil) if the user cancels or leaves the name blank.
pub fn prompt_new_name(drawings: List(Drawing)) -> Result(String, Nil) {
  let name = string.trim(prompt_drawing_name())
  case name == "" || list.any(drawings, fn(d) { d.name == name }) {
    True -> Error(Nil)
    False -> Ok(name)
  }
}

fn seed_library() -> List(Drawing) {
  let drawings =
    list.map(examples.all(), fn(entry) {
      let #(name, source) = entry
      Drawing(name, source)
    })
  save_library(drawings)
  drawings
}

fn merge_extensions(drawings: List(Drawing)) -> List(Drawing) {
  // Drop retired topo_/fs_ entries (e.g. removed concepts) so they do not
  // resurface in the drawing dropdown once they are no longer extensions.
  let drawings = purge_stale_extensions(drawings)
  // Always refresh built-in extension sources so drawing improvements show up
  // without wiping the rest of the user's library.
  let merged =
    list.fold(topology.library_entries(), drawings, fn(acc, entry) {
      let #(name, source) = entry
      upsert(acc, name, source)
    })
  save_library(merged)
  merged
}

fn live_extension_names() -> List(String) {
  list.map(topology.library_entries(), fn(entry) {
    let #(name, _) = entry
    name
  })
}

fn purge_stale_extensions(drawings: List(Drawing)) -> List(Drawing) {
  let live = live_extension_names()
  list.filter(drawings, fn(drawing) {
    case
      string.starts_with(drawing.name, "topo_")
      || string.starts_with(drawing.name, "fs_")
    {
      True -> list.contains(live, drawing.name)
      False -> True
    }
  })
}

fn encode_library(drawings: List(Drawing)) -> String {
  json.array(drawings, of: encode_drawing)
  |> json.to_string
}

fn encode_drawing(drawing: Drawing) -> json.Json {
  json.object([
    #("name", json.string(drawing.name)),
    #("source", json.string(drawing.source)),
  ])
}

fn decode_library(raw: String) -> Result(List(Drawing), Nil) {
  json.parse(raw, decode.list(drawing_decoder()))
  |> result.replace_error(Nil)
}

fn drawing_decoder() -> decode.Decoder(Drawing) {
  use name <- decode.field("name", decode.string)
  use source <- decode.field("source", decode.string)
  decode.success(Drawing(name, source))
}
