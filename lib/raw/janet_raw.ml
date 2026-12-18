open! Core

type janet

external init : unit -> int = "init"

external deinit : unit -> unit = "deinit"

external core_env : unit -> janet = "core_env"

external dostring : janet -> string -> string -> janet -> int = "dostring"

external janet : unit -> janet = "janet"

external type_ : janet -> int = "type"

external unwrap_double : janet -> float = "unwrap_double"

external unwrap_boolean : janet -> bool = "unwrap_boolean"

external wrap_string : string -> janet = "wrap_string"

external unwrap_string : janet -> string = "unwrap_string"

external unwrap_symbol : janet -> string = "unwrap_symbol"

external unwrap_keyword : janet -> string = "unwrap_keyword"

external table_get : janet -> janet -> janet = "table_get"

(* Constants *)
let do_error_runtime = 0x01

let do_error_compile = 0x02

let do_error_parse = 0x04
