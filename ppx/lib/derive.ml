open! Base
open Ppxlib
open Ast_builder.Default
open Ast_helper

let rec janet_of_type typ =
  let loc = typ.ptyp_loc in
  match typ with
  | [%type: int] ->
      [%expr fun ~vm:_ -> Ppx_janet_runtime.janet_of_int]
  | [%type: string] ->
      [%expr fun ~vm:_ s -> Janet.Value.String s]
  | [%type: bool] ->
      [%expr fun ~vm:_ b -> Janet.Value.Boolean b]
  | [%type: float] ->
      [%expr fun ~vm:_ f -> Janet.Value.Number f]
  | [%type: [%t? t] list] ->
      [%expr
        fun ~vm ->
          Ppx_janet_runtime.janet_of_list ~vm ~f:([%e janet_of_type t] ~vm)]
  (* Type alias: "guess" the name. Feels weird but seems conventional? *)
  | {ptyp_desc= Ptyp_constr ({txt= Lident name; _}, []); _} ->
      evar ~loc ("janet_of_" ^ name)
  | _ ->
      Location.raise_errorf ~loc "No support for this type: %s"
        (string_of_core_type typ)

let rec type_of_janet typ =
  let loc = typ.ptyp_loc in
  match typ with
  | [%type: int] ->
      [%expr
        fun x ->
          match Janet.Value.view x with
          | Number f ->
              Int.of_float f
          | _ ->
              failwith "TODO"]
  | [%type: string] ->
      [%expr
        fun x ->
          match Janet.Value.view x with String s -> s | _ -> failwith "TODO"]
  | [%type: bool] ->
      [%expr
        fun x ->
          match Janet.Value.view x with Boolean b -> b | _ -> failwith "TODO"]
  | [%type: float] ->
      [%expr
        fun x ->
          match Janet.Value.view x with Number f -> f | _ -> failwith "TODO"]
  | [%type: [%t? t] list] ->
      [%expr Ppx_janet_runtime.list_of_janet ~f:[%e type_of_janet t]]
  (* Type alias: "guess" the name. Feels weird but seems conventional? *)
  | {ptyp_desc= Ptyp_constr ({txt= Lident name; _}, []); _} ->
      evar ~loc (name ^ "_of_janet")
  | _ ->
      Location.raise_errorf ~loc "No support for this type: %s"
        (string_of_core_type typ)

let generator ~ctxt (_rec_flag, type_decls) =
  let loc = Expansion_context.Deriver.derived_item_loc ctxt in
  List.concat_map
    ~f:(fun typ_decl ->
      let janet_of_t_name = {loc; txt= "janet_of_" ^ typ_decl.ptype_name.txt} in
      let janet_of_t =
        match typ_decl with
        | {ptype_kind= Ptype_abstract; ptype_manifest; _} -> (
          match ptype_manifest with
          | Some t ->
              janet_of_type t
          | None ->
              Location.raise_errorf ~loc "Cannot derive anything for this type"
          )
        | {ptype_kind= Ptype_record dec_list; _} ->
            [%expr
              fun ~vm
                  (x :
                    [%t
                      ptyp_constr ~loc
                        {loc; txt= Lident typ_decl.ptype_name.txt}
                        []] ) ->
                Janet.Value.Struct
                  (Janet.Struct.of_alist ~vm
                     [%e
                       elist ~loc
                         (List.map dec_list ~f:(fun dec ->
                              [%expr
                                (* Too opinionated? *)
                                Janet.Value.Keyword
                                  [%e estring ~loc dec.pld_name.txt]
                              , [%e janet_of_type dec.pld_type] ~vm
                                  [%e
                                    pexp_field ~loc [%expr x]
                                      {loc; txt= Lident dec.pld_name.txt}]] ) )] )]
        | _ ->
            Location.raise_errorf ~loc "Cannot derive anything for this type"
      in
      let t_of_janet =
        match typ_decl with
        | {ptype_kind= Ptype_abstract; ptype_manifest; _} -> (
          match ptype_manifest with
          | Some t ->
              [%expr
                fun (x : Janet.Value.t) :
                    [%t
                      ptyp_constr ~loc
                        {loc; txt= Lident typ_decl.ptype_name.txt}
                        []] -> [%e type_of_janet t] x]
          | None ->
              Location.raise_errorf ~loc "Cannot derive anything for this type"
          )
        | {ptype_kind= Ptype_record dec_list; _} ->
            [%expr
              fun (x : Janet.Value.t) :
                  [%t
                    ptyp_constr ~loc
                      {loc; txt= Lident typ_decl.ptype_name.txt}
                      []] ->
                match Janet.Value.view x with
                | Struct s ->
                    [%e
                      pexp_record ~loc
                        (List.map dec_list ~f:(fun dec ->
                             ( {loc; txt= Lident dec.pld_name.txt}
                             , [%expr
                                 Janet.Struct.get s
                                   (Janet.Value.Keyword
                                      [%e estring ~loc dec.pld_name.txt] )
                                 |> [%e type_of_janet dec.pld_type]] ) ) )
                        None]
                | _ ->
                    failwith "TODO"]
        | _ ->
            Location.raise_errorf ~loc "Cannot derive anything for this type"
      in
      let t_of_janet_name = {loc; txt= typ_decl.ptype_name.txt ^ "_of_janet"} in
      [ [%stri let rec [%p Pat.var janet_of_t_name] = [%e janet_of_t]]
      ; [%stri let rec [%p Pat.var t_of_janet_name] = [%e t_of_janet]] ] )
    type_decls
