import builtins
import drawing
import errors
import gleam/io
import gleam/int
import gleam/list
import gleam/result
import parser
import topology

pub fn main() {
  let c = topology.default_concept()
  list.each([topology.Dim2, topology.Dim3, topology.Dim4], fn(d) {
    let src =
      topology.source_for(c, d, topology.Discrete, 40)
      |> topology.with_case(40)
      |> topology.with_view(40, -20)
    case parser.parse_program(src, builtins.global_frame()) {
      Error(e) -> io.println("parse " <> topology.dimension_value(d) <> ": " <> e)
      Ok(p) ->
        case drawing.try_draw(80, p) {
          Ok(ps) -> io.println("OK " <> topology.dimension_value(d) <> " n=" <> int.to_string(list.length(ps)))
          Error(e) -> io.println("FAIL " <> topology.dimension_value(d) <> ": " <> errors.error_message(e))
        }
    }
  })
}
