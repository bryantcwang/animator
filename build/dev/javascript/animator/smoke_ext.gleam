import builtins
import drawing
import errors
import function_spaces
import gleam/io
import gleam/list
import gleam/int
import gleam/result
import parser
import topology

pub fn main() {
  list.each(topology.concepts, fn(c) {
    list.each(
      [topology.Euclidean, topology.Discrete, topology.Hausdorff],
      fn(m) {
        list.each([topology.Dim2, topology.Dim3, topology.Dim4], fn(d) {
          let src =
            topology.source_for(c, d, m, 40)
            |> topology.with_case(55)
            |> topology.with_view(10, -5)
          case run(40, src) {
            Ok(n) ->
              io.println(
                "OK topo "
                <> c.name
                <> " "
                <> topology.metric_value(m)
                <> " "
                <> topology.dimension_value(d)
                <> " n="
                <> int.to_string(n),
              )
            Error(e) ->
              io.println(
                "FAIL topo "
                <> c.name
                <> " "
                <> topology.metric_value(m)
                <> " "
                <> topology.dimension_value(d)
                <> ": "
                <> e,
              )
          }
        })
      },
    )
  })
  list.each(function_spaces.concepts, fn(c) {
    list.each([topology.Dim2, topology.Dim3, topology.Dim4], fn(d) {
      let src =
        function_spaces.source_for(c, d, 40)
        |> topology.with_case(55)
        |> topology.with_view(10, -5)
      case run(60, src) {
        Ok(n) ->
          io.println(
            "OK fs "
            <> c.name
            <> " "
            <> topology.dimension_value(d)
            <> " n="
            <> int.to_string(n),
          )
        Error(e) ->
          io.println(
            "FAIL fs " <> c.name <> " " <> topology.dimension_value(d) <> ": " <> e,
          )
      }
      case run(20, src) {
        Ok(_) -> Nil
        Error(e) -> io.println("FAIL fs@20 " <> c.name <> ": " <> e)
      }
    })
  })
}

fn run(slider: Int, source: String) -> Result(Int, String) {
  case parser.parse_program(source, builtins.global_frame()) {
    Error(msg) -> Error(msg)
    Ok(program) ->
      drawing.try_draw(slider, program)
      |> result.map(list.length)
      |> result.map_error(errors.error_message)
  }
}
