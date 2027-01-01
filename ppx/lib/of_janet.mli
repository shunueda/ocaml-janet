(** Janet to OCaml. *)

open Ppxlib

val str_type_decl :
     ctxt:Expansion_context.Deriver.t
  -> rec_flag * type_declaration list
  -> structure

val sig_type_decl :
     ctxt:Expansion_context.Deriver.t
  -> rec_flag * type_declaration list
  -> signature
