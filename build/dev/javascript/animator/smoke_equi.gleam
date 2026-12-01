import builtins
import drawing
import errors
import function_spaces
import gleam/io
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import parser
import topology

pub fn main() {
  let c = case function_spaces.find("fs_equicontinuity") {
    Some(c) -> c
    None -> function_spaces.default_concept()
  }
  list.each([10, 90], fn(s) {
    let src = function_spaces.source_for(c, topology.Dim2, 40) |> topology.with_case(55)
    case parser.parse_program(src, builtins.global_frame()) {
      Error(e) -> io.println("parse: " <> e)
      Ok(p) -> case drawing.try_draw(s, p) {
        Ok(ps) -> io.println("OK s=" <> int.to_string(s) <> " n=" <> int.to_string(list.length(ps)))
        Error(e) -> io.println("FAIL: " <> errors.error_message(e))
      }
    }
  })
}
