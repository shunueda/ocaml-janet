open! Base

type t

type error = Parse of string | Compile of string | Runtime of Value.t
[@@deriving sexp_of]

val create : vm:Vm.t -> t

val dostring : t -> ?source:string -> string -> (Value.t, error) Result.t

val dostring_exn : t -> ?source:string -> string -> Value.t

val lookup : t -> string -> Value.t option

val define : t -> ?doc:string -> string -> Value.data -> unit
