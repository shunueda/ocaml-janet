type t = [`Value] Handle.t [@@deriving sexp_of]

type fiber = [`Fiber] Handle.t

type array = [`Array] Handle.t

type tuple = [`Tuple] Handle.t

type table = [`Table] Handle.t

type struct_ = [`Struct] Handle.t

type buffer = [`Buffer] Handle.t

type function_ = [`Function] Handle.t

type cfunction = [`Cfunction] Handle.t

type abstract = [`Abstract] Handle.t

type pointer = [`Pointer] Handle.t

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
[@@deriving sexp_of]

val view : t -> data

val to_string : t -> string

val to_string_hum : t -> string

val compare : t -> t -> int

val equal : t -> t -> bool

val hash : t -> int

module Private : sig
  val to_raw : data -> Raw.t
end
