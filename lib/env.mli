open! Core

type t = Janet_raw.env

val create : 'a -> Janet_raw.env

val dostring :
     str:string
  -> source:string
  -> Janet_raw.env
  -> (Value.t, Eval_error.t) Result.t

val dostring_exn : str:string -> source:string -> Janet_raw.env -> Value.t
