open! Core

type env

external init : unit -> int = "init"

external deinit : unit -> unit = "deinit"

external core_env : unit -> env = "core_env"

external dostring : env -> string -> string -> int = "dostring"
