type t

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

module Private : sig
  val of_raw : Raw.t -> t

  val to_raw : t -> Raw.t

  val wrap : data -> t

  val of_table : table -> t

  val of_function : function_ -> t
end
