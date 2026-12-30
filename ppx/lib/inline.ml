open! Base
open Ppxlib
open Ast_builder.Default

let extension =
  let expander ~ctxt s =
    let loc = Expansion_context.Extension.extension_point_loc ctxt in
    let parsed =
      Ppx_string.parse ~config:Ppx_string.config_for_string ~string_loc:loc
        ~delimiter:None s
    in
    let texts, holes =
      List.map parsed.parts ~f:(function
        | Literal {txt; _} ->
            (txt, None)
        | Interpreted {value; _} ->
            let param = gen_symbol ~prefix:"arg" () in
            let txt =
              Printf.sprintf " %s "
                param (* Prevent adjacent hole from merging *)
            in
            (txt, Some (param, value)) )
      |> List.unzip
    in
    let params, args = List.filter_opt holes |> List.unzip in
    let source =
      Printf.sprintf "(fn [%s] %s\n)"
        (String.concat params ~sep:" ")
        (String.concat texts |> Syntax.parse_all_exn ~loc)
    in
    [%expr
      Ppx_janet_runtime.eval_function_exn [%e estring ~loc source]
        [%e elist ~loc args]]
  in
  Extension.V3.declare "janet" Extension.Context.expression
    Ast_pattern.(single_expr_payload (estring __))
    expander
