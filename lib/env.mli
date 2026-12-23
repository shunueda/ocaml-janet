open! Core

type t

type error = Parse of string | Compile of string | Runtime of string
[@@deriving sexp_of]

val create : Vm.t -> t

val dostring : str:string -> source:string -> t -> (Value.t, error) Result.t

val dostring_exn : str:string -> source:string -> t -> Value.t

val lookup : t -> string -> Value.t option

val define : ?doc:string -> t -> string -> Value.data -> unit
