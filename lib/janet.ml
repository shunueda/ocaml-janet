open! Core

type env

external init : unit -> unit = "init"

external env : unit -> env = "env"

external dostring : env -> string -> string -> unit = "dostring"
