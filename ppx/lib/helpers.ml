open! Base
open Ppxlib
open Ast_builder.Default

let self_type ~loc type_decl =
  ptyp_constr ~loc {loc; txt= Lident type_decl.ptype_name.txt} []

let unsupported ~loc =
  Location.raise_errorf ~loc "Cannot derive anything for this type"
