open! Core

type t

val create : Vm.t -> t

val dostring :
  str:string -> source:string -> t -> (Value.t, Eval_error.t) Result.t

val dostring_exn : str:string -> source:string -> t -> Value.t

val lookup : t -> string -> Value.t option

val define : ?doc:string -> t -> string -> Value.data -> unit
