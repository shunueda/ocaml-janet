open! Base
open Ppxlib
open Ast_builder.Default
open Ast_helper

let rec expr_of_type typ =
  let loc = typ.ptyp_loc in
  match typ with
  | [%type: int] ->
      [%expr fun ~vm:_ i -> Janet.Value.Number (Float.of_int i)]
  | [%type: string] ->
      [%expr fun ~vm:_ s -> Janet.Value.String s]
  | [%type: bool] ->
      [%expr fun ~vm:_ b -> Janet.Value.Boolean b]
  | [%type: float] ->
      [%expr fun ~vm:_ f -> Janet.Value.Number f]
  | [%type: [%t? t] list] ->
      [%expr
        fun ~vm ls ->
          Janet.Value.Array
            ( List.map ~f:(fun e -> [%e expr_of_type t] ~vm e) ls
            |> Janet.Array.of_list ~vm )]
  (* Type alias: "guess" the name. Feels weird but seems conventional? *)
  | {ptyp_desc= Ptyp_constr ({txt= Lident name; _}, []); _} ->
      evar ~loc ("janet_of_" ^ name)
  | _ ->
      Location.raise_errorf ~loc "No support for this type: %s"
        (string_of_core_type typ)

let generate_impl ~ctxt (_rec_flag, type_decls) =
  let loc = Expansion_context.Deriver.derived_item_loc ctxt in
  List.map
    ~f:(fun typ_decl ->
      match typ_decl with
      | {ptype_kind= Ptype_abstract; ptype_manifest; _} -> (
        match ptype_manifest with
        | Some t ->
            let func_name = {loc; txt= "janet_of_" ^ typ_decl.ptype_name.txt} in
            [%stri
              let [%p Pat.var func_name] =
               fun ~vm x -> [%e expr_of_type t] ~vm x]
        | None ->
            Location.raise_errorf ~loc "Cannot derive anything for this type" )
      | _ ->
          Location.raise_errorf ~loc "Cannot derive anything for this type" )
    type_decls

let init () =
  Deriving.add "janet"
    ~str_type_decl:(Deriving.Generator.V2.make_noarg generate_impl)
