open! Core

type t = Parse of string | Compile of string | Runtime of string
[@@deriving sexp_of]

let to_error t = Error.create_s [%sexp (t : t)]
