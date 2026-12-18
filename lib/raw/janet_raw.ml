open! Core

type janet

type table

(* TODO: simple for now *)
type janet_type = Number | Nil | Boolean | String | Other

external init : unit -> int = "init"

external deinit : unit -> unit = "deinit"

external core_env : unit -> table = "core_env"

external dostring : table -> string -> string -> janet -> int = "dostring"

external table : int -> table = "table"

external janet : unit -> janet = "janet"

external type_ : janet -> int = "type"

external unwrap_double : janet -> float = "unwrap_double"

external unwrap_boolean : janet -> bool = "unwrap_boolean"

external wrap_string : string -> janet = "wrap_string"

external unwrap_string : janet -> string = "unwrap_string"

external unwrap_symbol : janet -> string = "unwrap_symbol"

external unwrap_keyword : janet -> string = "unwrap_keyword"

external unwrap_table : janet -> table = "unwrap_table"

external table_get : table -> janet -> janet = "table_get"

(* Constants *)
let do_error_runtime = 0x01

let do_error_compile = 0x02

let do_error_parse = 0x04
