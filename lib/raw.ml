open! Base

type t

type vm

type kind =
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

type binding =
  | Binding_none
  | Binding_def
  | Binding_var
  | Binding_macro
  | Binding_dynamic_def
  | Binding_dynamic_macro

external init : unit -> int = "ocaml_janet_init"

external deinit : unit -> unit = "ocaml_janet_deinit"

external vm_alloc : unit -> vm = "ocaml_janet_vm_alloc"

external vm_free : vm -> unit = "ocaml_janet_vm_free"

external vm_save : vm -> unit = "ocaml_janet_vm_save"

external vm_load : vm -> unit = "ocaml_janet_vm_load"

external core_env : t option -> t = "ocaml_janet_core_env"

external dostring : t -> string -> string option -> t -> int
  = "ocaml_janet_dostring"

external dobytes : t -> string -> int -> string option -> t -> int
  = "ocaml_janet_dobytes"

external type_ : t -> kind = "ocaml_janet_type"

external wrap_nil : unit -> t = "ocaml_janet_wrap_nil"

external wrap_boolean : bool -> t = "ocaml_janet_wrap_boolean"

external unwrap_boolean : t -> bool = "ocaml_janet_unwrap_boolean"

external wrap_number_safe : float -> t = "ocaml_janet_wrap_number_safe"

external unwrap_number : t -> float = "ocaml_janet_unwrap_number"

external stringv : string -> int -> t = "ocaml_janet_stringv"

external unwrap_string : t -> string = "ocaml_janet_unwrap_string"

external symbolv : string -> int -> t = "ocaml_janet_symbolv"

external unwrap_symbol : t -> string = "ocaml_janet_unwrap_symbol"

external keywordv : string -> int -> t = "ocaml_janet_keywordv"

external unwrap_keyword : t -> string = "ocaml_janet_unwrap_keyword"

external table_get : t -> t -> t = "ocaml_janet_table_get"

external pcall : t -> int -> t array -> t -> t -> int = "ocaml_janet_pcall"

external fiber : t -> int -> int -> t array -> t option = "ocaml_janet_fiber"

external continue : t -> t -> t -> int = "ocaml_janet_continue"

external schedule : t -> t -> unit = "ocaml_janet_schedule"

external loop_fiber : t -> int = "ocaml_janet_loop_fiber"

external current_fiber : unit -> t option = "ocaml_janet_current_fiber"

external resolve : t -> t -> t -> binding = "ocaml_janet_resolve"

external def : t -> string -> t -> string option -> unit = "ocaml_janet_def"

external array_peek : t -> t = "ocaml_janet_array_peek"

external array : int -> t = "ocaml_janet_array"

external array_push : t -> t -> unit = "ocaml_janet_array_push"

external array_pop : t -> t = "ocaml_janet_array_pop"

external putindex : t -> int -> t -> unit = "ocaml_janet_putindex"

external gcroot : t -> unit = "ocaml_janet_gcroot"

external table : int -> t = "ocaml_janet_table"

external table_put : t -> t -> t -> unit = "ocaml_janet_table_put"

external table_remove : t -> t -> t = "ocaml_janet_table_remove"

external table_proto : t -> t option = "ocaml_janet_table_proto"

external table_set_proto : t -> t option -> unit = "ocaml_janet_table_set_proto"

external equals : t -> t -> bool = "ocaml_janet_equals"

external hash : t -> int = "ocaml_janet_hash"

external compare : t -> t -> int = "ocaml_janet_compare"

external next : t -> t -> t = "ocaml_janet_next"

external length : t -> int = "ocaml_janet_length"

external get : t -> t -> t = "ocaml_janet_get"

external tuple_n : t array -> int -> t = "ocaml_janet_tuple_n"

external table_to_struct : t -> t = "ocaml_janet_table_to_struct"

external buffer : int -> t = "ocaml_janet_buffer"

external buffer_push_bytes : t -> string -> int -> unit
  = "ocaml_janet_buffer_push_bytes"

external to_string : t -> t = "ocaml_janet_to_string"

external describe : t -> t = "ocaml_janet_description"

external pretty : t -> int -> int -> t -> t = "ocaml_janet_pretty"

external put : t -> t -> t -> unit = "ocaml_janet_put"

external setdyn : string -> t -> unit = "ocaml_janet_setdyn"

(* Constants *)
let do_error_runtime = 0x01

let do_error_compile = 0x02

let do_error_parse = 0x04

let recursion_guard = 1024

let pretty_color = 1

let pretty_oneline = 2

let pretty_notrunc = 4

let status_dead = 0

let signal_ok = 0

let signal_error = 1

let signal_debug = 2

let signal_yield = 3

let signal_user0 = 4

let signal_user1 = 5

let signal_user2 = 6

let signal_user3 = 7

let signal_user4 = 8

let signal_user5 = 9

let signal_user6 = 10

let signal_user7 = 11

let signal_user8 = 12

let signal_user9 = 13

let signal_interrupt = signal_user8

let signal_event = signal_user9
