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

type view =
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

val view : t -> view

val wrap : view -> t

module Private : sig
  val of_janet : Janet_raw.janet -> t

  val to_janet : t -> Janet_raw.janet

  val of_table : table -> t

  val of_function : function_ -> t
end
