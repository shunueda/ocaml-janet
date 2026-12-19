open! Core

type janet

type janet_type =
  | Number
  | Nil
  | Boolean
  | Fiber
  | String
  | Symbol
  | Keyword
  | Array
  | Tuple
  | Table
  | Struct
  | Buffer
  | Function
  | Cfunction
  | Abstract
  | Pointer

external init : unit -> int = "ocaml_janet_init"

external deinit : unit -> unit = "ocaml_janet_deinit"

external core_env : unit -> janet = "ocaml_janet_core_env"

external dostring : janet -> string -> string -> janet -> int
  = "ocaml_janet_dostring"

external type_ : janet -> janet_type = "ocaml_janet_type"

external wrap_nil : unit -> janet = "ocaml_janet_wrap_nil"

external wrap_boolean : bool -> janet = "ocaml_janet_wrap_boolean"

external unwrap_boolean : janet -> bool = "ocaml_janet_unwrap_boolean"

external wrap_number_safe : float -> janet = "ocaml_janet_wrap_number_safe"

external unwrap_number : janet -> float = "ocaml_janet_unwrap_number"

external stringv : string -> janet = "ocaml_janet_stringv"

external unwrap_string : janet -> string = "ocaml_janet_unwrap_string"

external symbolv : string -> janet = "ocaml_janet_symbolv"

external unwrap_symbol : janet -> string = "ocaml_janet_unwrap_symbol"

external keywordv : string -> janet = "ocaml_janet_keywordv"

external unwrap_keyword : janet -> string = "ocaml_janet_unwrap_keyword"

external table_get : janet -> janet -> janet = "ocaml_janet_table_get"

external pcall : janet -> int -> janet array -> janet -> janet -> int
  = "ocaml_janet_pcall"

(* Constants *)
let do_error_runtime = 0x01

let do_error_compile = 0x02

let do_error_parse = 0x04
