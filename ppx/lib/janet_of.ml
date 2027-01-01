open! Base
open Ppxlib
open Ast_builder.Default

let rec expr_of_type typ =
  let loc = typ.ptyp_loc in
  match typ with
  | [%type: int] ->
      [%expr Ppx_janet_runtime.janet_of_int]
  | [%type: string] ->
      [%expr Ppx_janet_runtime.janet_of_string]
  | [%type: bool] ->
      [%expr Ppx_janet_runtime.janet_of_bool]
  | [%type: float] ->
      [%expr Ppx_janet_runtime.janet_of_float]
  | [%type: [%t? t] list] ->
      [%expr
        fun ~vm ->
          Ppx_janet_runtime.janet_of_list ~vm ~f:([%e expr_of_type t] ~vm)]
  | [%type: [%t? t] option] ->
      [%expr
        fun ~vm ->
          Ppx_janet_runtime.janet_of_option ~vm ~f:([%e expr_of_type t] ~vm)]
  | {ptyp_desc= Ptyp_tuple types; _} ->
      let names = List.map types ~f:(fun _ -> gen_symbol ~prefix:"x" ()) in
      let values =
        List.map2_exn names types ~f:(fun name t ->
            [%expr [%e expr_of_type t] ~vm [%e evar ~loc name]] )
      in
      [%expr
        fun ~vm [%p ppat_tuple ~loc (List.map names ~f:(pvar ~loc))] ->
          Janet.Value.Tuple (Janet.Tuple.of_list ~vm [%e elist ~loc values])]
  (* Type alias: "guess" the name. Feels weird but seems conventional? *)
  | {ptyp_desc= Ptyp_constr (id, []); _} ->
      type_constr_conv ~loc id ~f:(fun name -> "janet_of_" ^ name) []
  | _ ->
      Location.raise_errorf ~loc "No support for this type: %s"
        (string_of_core_type typ)

let expr ~loc type_decl =
  match type_decl with
  | {ptype_kind= Ptype_abstract; ptype_manifest= Some t; _} ->
      expr_of_type t
  | {ptype_kind= Ptype_record fields; _} ->
      let pairs =
        List.map fields ~f:(fun {pld_name= {txt= name; _}; pld_type; _} ->
            [%expr
              (* Too opinionated? *)
              Janet.Value.Keyword [%e estring ~loc name]
            , [%e expr_of_type pld_type] ~vm
                [%e pexp_field ~loc [%expr x] {loc; txt= Lident name}]] )
      in
      [%expr
        fun ~vm (x : [%t Helpers.self_type ~loc type_decl]) ->
          Janet.Value.Struct (Janet.Struct.of_alist ~vm [%e elist ~loc pairs])]
  | _ ->
      Helpers.unsupported ~loc

let name type_decl =
  let type_name = type_decl.ptype_name.txt in
  "janet_of_" ^ type_name

let str_type_decl ~ctxt (_rec_flag, type_decls) =
  let loc = Expansion_context.Deriver.derived_item_loc ctxt in
  List.map type_decls ~f:(fun type_decl ->
      [%stri let rec [%p pvar ~loc (name type_decl)] = [%e expr ~loc type_decl]] )

let sig_type_decl ~ctxt (_rec_flag, type_decls) =
  let loc = Expansion_context.Deriver.derived_item_loc ctxt in
  List.map type_decls ~f:(fun type_decl ->
      let t = Helpers.self_type ~loc type_decl in
      let type_ = [%type: vm:Janet.Vm.t -> [%t t] -> Janet.Value.data] in
      let name = {loc; txt= name type_decl} in
      psig_value ~loc (value_description ~loc ~name ~type_ ~prim:[]) )
