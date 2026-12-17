open! Core

type env

external init : unit -> int = "init"

external deinit : unit -> unit = "deinit"

external core_env : unit -> env = "core_env"

external dostring : env -> string -> string -> int = "dostring"

external table : int -> env = "table"

external shim_table_set_proto : env -> env -> unit = "shim_table_set_proto"
