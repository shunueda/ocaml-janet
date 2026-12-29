open! Base
open Ppxlib
open Ast_builder.Default

let expander ~loc ~path s =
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
          (param, Some (param, value)) )
    |> List.unzip
  in
  let params, args = List.filter_opt holes |> List.unzip in
  let source =
    Printf.sprintf "(fn [%s] %s)"
      (String.concat params ~sep:" ")
      (String.concat texts)
  in
  [%expr
    Ppx_janet_runtime.eval_function_exn [%e estring ~loc source]
      [%e elist ~loc args]]

let extension =
  Extension.declare "janet" Extension.Context.expression
    Ast_pattern.(single_expr_payload (estring __))
    expander

let rule = Context_free.Rule.extension extension

let () = Driver.register_transformation ~rules:[rule] "ppx_janet"
