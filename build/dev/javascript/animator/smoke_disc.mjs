//# sourceMappingURL=smoke_disc.mjs.map
import * as $int from "../gleam_stdlib/gleam/int.mjs";
import * as $io from "../gleam_stdlib/gleam/io.mjs";
import * as $list from "../gleam_stdlib/gleam/list.mjs";
import * as $result from "../gleam_stdlib/gleam/result.mjs";
import * as $builtins from "./builtins.mjs";
import * as $drawing from "./drawing.mjs";
import * as $errors from "./errors.mjs";
import { Ok, List$Empty$const as $List$Empty$const, prepend as listPrepend } from "./gleam.mjs";
import * as $parser from "./parser.mjs";
import * as $topology from "./topology.mjs";

export function main() {
  let c = $topology.default_concept();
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
      let _pipe = $topology.source_for(
        c,
        d,
        $topology.Metric$Discrete$const,
        40,
      );
      let _pipe$1 = $topology.with_case(_pipe, 40);
      _block = $topology.with_view(_pipe$1, 40, -20);
      let src = _block;
      let $ = $parser.parse_program(src, $builtins.global_frame());
      if ($ instanceof Ok) {
        let p = $[0];
        let $1 = $drawing.try_draw(80, p);
        if ($1 instanceof Ok) {
          let ps = $1[0];
          return $io.println(
            (("OK " + $topology.dimension_value(d)) + " n=") + $int.to_string(
              $list.length(ps),
            ),
          );
        } else {
          let e = $1[0];
          return $io.println(
            (("FAIL " + $topology.dimension_value(d)) + ": ") + $errors.error_message(
              e,
            ),
          );
        }
      } else {
        let e = $[0];
        return $io.println(
          (("parse " + $topology.dimension_value(d)) + ": ") + e,
        );
      }
    },
  );
}
