open! Base

external closure : (Raw.t array -> (Raw.t, Raw.t) Result.t) -> Raw.t
  = "ocaml_janet_closure"
