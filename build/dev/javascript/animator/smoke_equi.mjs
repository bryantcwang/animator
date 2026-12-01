//# sourceMappingURL=smoke_equi.mjs.map
import * as $int from "../gleam_stdlib/gleam/int.mjs";
import * as $io from "../gleam_stdlib/gleam/io.mjs";
import * as $list from "../gleam_stdlib/gleam/list.mjs";
import * as $option from "../gleam_stdlib/gleam/option.mjs";
import { None, Some } from "../gleam_stdlib/gleam/option.mjs";
import * as $builtins from "./builtins.mjs";
import * as $drawing from "./drawing.mjs";
import * as $errors from "./errors.mjs";
import * as $function_spaces from "./function_spaces.mjs";
import { Ok, List$Empty$const as $List$Empty$const, prepend as listPrepend } from "./gleam.mjs";
import * as $parser from "./parser.mjs";
import * as $topology from "./topology.mjs";

export function main() {
  let _block;
  let $ = $function_spaces.find("fs_equicontinuity");
  if ($ instanceof Some) {
    let c = $[0];
    _block = c;
  } else {
    _block = $function_spaces.default_concept();
  }
  let c = _block;
  return $list.each(
    listPrepend(10, listPrepend(90, $List$Empty$const)),
    (s) => {
      let _block$1;
      let _pipe = $function_spaces.source_for(
        c,
        $topology.Dimension$Dim2$const,
        40,
      );
      _block$1 = $topology.with_case(_pipe, 55);
      let src = _block$1;
      let $1 = $parser.parse_program(src, $builtins.global_frame());
      if ($1 instanceof Ok) {
        let p = $1[0];
        let $2 = $drawing.try_draw(s, p);
        if ($2 instanceof Ok) {
          let ps = $2[0];
          return $io.println(
            (("OK s=" + $int.to_string(s)) + " n=") + $int.to_string(
              $list.length(ps),
            ),
          );
        } else {
          let e = $2[0];
          return $io.println("FAIL: " + $errors.error_message(e));
        }
      } else {
        let e = $1[0];
        return $io.println("parse: " + e);
      }
    },
  );
}
