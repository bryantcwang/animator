//# sourceMappingURL=smoke_ext.mjs.map
import * as $int from "../gleam_stdlib/gleam/int.mjs";
import * as $io from "../gleam_stdlib/gleam/io.mjs";
import * as $list from "../gleam_stdlib/gleam/list.mjs";
import * as $result from "../gleam_stdlib/gleam/result.mjs";
import * as $builtins from "./builtins.mjs";
import * as $drawing from "./drawing.mjs";
import * as $errors from "./errors.mjs";
import * as $function_spaces from "./function_spaces.mjs";
import { Ok, List$Empty$const as $List$Empty$const, prepend as listPrepend } from "./gleam.mjs";
import * as $parser from "./parser.mjs";
import * as $topology from "./topology.mjs";

function run(slider, source) {
  let $ = $parser.parse_program(source, $builtins.global_frame());
  if ($ instanceof Ok) {
    let program = $[0];
    let _pipe = $drawing.try_draw(slider, program);
    let _pipe$1 = $result.map(_pipe, $list.length);
    return $result.map_error(_pipe$1, $errors.error_message);
  } else {
    return $;
  }
}

export function main() {
  $list.each(
    $topology.concepts,
    (c) => {
      return $list.each(
        listPrepend(
          $topology.Metric$Euclidean$const,
          listPrepend(
            $topology.Metric$Discrete$const,
            listPrepend($topology.Metric$Hausdorff$const, $List$Empty$const),
          ),
        ),
        (m) => {
          return $list.each(
            listPrepend(
              $topology.Dimension$Dim2$const,
              listPrepend(
                $topology.Dimension$Dim3$const,
                listPrepend($topology.Dimension$Dim4$const, $List$Empty$const),
              ),
            ),
            (d) => {
              let _block;
              let _pipe = $topology.source_for(c, d, m, 40);
              let _pipe$1 = $topology.with_case(_pipe, 55);
              _block = $topology.with_view(_pipe$1, 10, -5);
              let src = _block;
              let $ = run(40, src);
              if ($ instanceof Ok) {
                let n = $[0];
                return $io.println(
                  (((((("OK topo " + c.name) + " ") + $topology.metric_value(m)) + " ") + $topology.dimension_value(
                    d,
                  )) + " n=") + $int.to_string(n),
                );
              } else {
                let e = $[0];
                return $io.println(
                  (((((("FAIL topo " + c.name) + " ") + $topology.metric_value(
                    m,
                  )) + " ") + $topology.dimension_value(d)) + ": ") + e,
                );
              }
            },
          );
        },
      );
    },
  );
  return $list.each(
    $function_spaces.concepts,
    (c) => {
      return $list.each(
        listPrepend(
          $topology.Dimension$Dim2$const,
          listPrepend(
            $topology.Dimension$Dim3$const,
            listPrepend($topology.Dimension$Dim4$const, $List$Empty$const),
          ),
        ),
        (d) => {
          let _block;
          let _pipe = $function_spaces.source_for(c, d, 40);
          let _pipe$1 = $topology.with_case(_pipe, 55);
          _block = $topology.with_view(_pipe$1, 10, -5);
          let src = _block;
          let $ = run(60, src);
          if ($ instanceof Ok) {
            let n = $[0];
            $io.println(
              (((("OK fs " + c.name) + " ") + $topology.dimension_value(d)) + " n=") + $int.to_string(
                n,
              ),
            );
          } else {
            let e = $[0];
            $io.println(
              (((("FAIL fs " + c.name) + " ") + $topology.dimension_value(d)) + ": ") + e,
            );
          }
          let $1 = run(20, src);
          if ($1 instanceof Ok) {
            return undefined;
          } else {
            let e = $1[0];
            return $io.println((("FAIL fs@20 " + c.name) + ": ") + e);
          }
        },
      );
    },
  );
}
