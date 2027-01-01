open! Base
open Ppxlib
open Ast_builder.Default

let rec expr_of_type typ =
  let loc = typ.ptyp_loc in
  match typ with
  | [%type: int] ->
      [%expr Ppx_janet_runtime.int_of_janet]
  | [%type: string] ->
      [%expr Ppx_janet_runtime.string_of_janet]
  | [%type: bool] ->
      [%expr Ppx_janet_runtime.bool_of_janet]
  | [%type: float] ->
      [%expr Ppx_janet_runtime.float_of_janet]
  | [%type: [%t? t] list] ->
      [%expr Ppx_janet_runtime.list_of_janet ~f:[%e expr_of_type t]]
  | [%type: [%t? t] option] ->
      [%expr Ppx_janet_runtime.option_of_janet ~f:[%e expr_of_type t]]
  | {ptyp_desc= Ptyp_tuple types; _} ->
      let names = List.map types ~f:(fun _ -> gen_symbol ~prefix:"x" ()) in
      let values =
        List.map2_exn names types ~f:(fun name t ->
            [%expr [%e expr_of_type t] [%e evar ~loc name]] )
      in
      [%expr
        fun x ->
          match Ppx_janet_runtime.list_of_janet x ~f:(fun item -> item) with
          | [%p plist ~loc (List.map names ~f:(pvar ~loc))] ->
              [%e pexp_tuple ~loc values]
          | _ ->
              Ppx_janet_runtime.raise_wrong_length x
                ~expected:[%e eint ~loc (List.length types)]]
  (* Type alias: "guess" the name. Feels weird but seems conventional? *)
  | {ptyp_desc= Ptyp_constr (id, []); _} ->
      type_constr_conv ~loc id ~f:(fun name -> name ^ "_of_janet") []
  | _ ->
      Location.raise_errorf ~loc "No support for this type: %s"
        (string_of_core_type typ)

let expr ~loc type_decl =
  let body =
    match type_decl with
    | {ptype_kind= Ptype_abstract; ptype_manifest= Some t; _} ->
        [%expr [%e expr_of_type t] x]
    | {ptype_kind= Ptype_record fields; _} ->
        let fields =
          List.map fields ~f:(fun {pld_name= {txt= name; _}; pld_type; _} ->
              ( {loc; txt= Lident name}
              , [%expr
                  Ppx_janet_runtime.field_exn x [%e estring ~loc name]
                  |> [%e expr_of_type pld_type]] ) )
        in
        pexp_record ~loc fields None
    | _ ->
        Helpers.unsupported ~loc
  in
  [%expr
    fun (x : Janet.Value.t) : [%t Helpers.self_type ~loc type_decl] -> [%e body]]

let name type_decl =
  let type_name = type_decl.ptype_name.txt in
  type_name ^ "_of_janet"

let str_type_decl ~ctxt (_rec_flag, type_decls) =
  let loc = Expansion_context.Deriver.derived_item_loc ctxt in
  List.map type_decls ~f:(fun type_decl ->
      [%stri let rec [%p pvar ~loc (name type_decl)] = [%e expr ~loc type_decl]] )

let sig_type_decl ~ctxt (_rec_flag, type_decls) =
  let loc = Expansion_context.Deriver.derived_item_loc ctxt in
  List.map type_decls ~f:(fun type_decl ->
      let t = Helpers.self_type ~loc type_decl in
      let type_ = [%type: Janet.Value.t -> [%t t]] in
      let name = {loc; txt= name type_decl} in
      psig_value ~loc (value_description ~loc ~name ~type_ ~prim:[]) )
