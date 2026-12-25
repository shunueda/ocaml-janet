type t [@@deriving sexp_of]

type fiber

type array

type tuple

type table

type struct_

type buffer

type function_

type cfunction

type abstract

type pointer

type data =
  | Number of float
  | Nil
  | Boolean of bool
  | Fiber of fiber
  | String of string
  | Symbol of string
  | Keyword of string
  | Array of array
  | Tuple of tuple
  | Table of table
  | Struct of struct_
  | Buffer of buffer
  | Function of function_
  | Cfunction of cfunction
  | Abstract of abstract
  | Pointer of pointer

val view : t -> data

val to_string : t -> string

val to_string_hum : t -> string

module Private : sig
  val of_raw : vm:Vm.t -> Raw.t -> t

  val vm : t -> Vm.t

  val to_raw : t -> Raw.t

  val to_janet : data -> Raw.t

  val of_table : table -> t

  val to_table : t -> table

  val of_function : function_ -> t

  val of_array : array -> t

  val to_array : t -> array

  val of_tuple : tuple -> t

  val to_tuple : t -> tuple

  val of_struct : struct_ -> t

  val to_struct : t -> struct_

  val of_buffer : buffer -> t

  val to_buffer : t -> buffer
end
