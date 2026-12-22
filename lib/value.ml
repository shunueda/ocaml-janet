open! Core

type t = Raw.t

type fiber = t

type array = t

type tuple = t

type table = t

type struct_ = t

type buffer = t

type function_ = t

type cfunction = t

type abstract = t

type pointer = t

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

let view j : data =
  match Raw.type_ j with
  | Raw.Number ->
      Number (Raw.unwrap_number j)
  | Raw.Nil ->
      Nil
  | Raw.Boolean ->
      Boolean (Raw.unwrap_boolean j)
  | Raw.Fiber ->
      Fiber j
  | Raw.String ->
      String (Raw.unwrap_string j)
  | Raw.Symbol ->
      Symbol (Raw.unwrap_symbol j)
  | Raw.Keyword ->
      Keyword (Raw.unwrap_keyword j)
  | Raw.Array ->
      Array j
  | Raw.Tuple ->
      Tuple j
  | Raw.Table ->
      Table j
  | Raw.Struct ->
      Struct j
  | Raw.Buffer ->
      Buffer j
  | Raw.Function ->
      Function j
  | Raw.Cfunction ->
      Cfunction j
  | Raw.Abstract ->
      Abstract j
  | Raw.Pointer ->
      Pointer j

let wrap (v : data) =
  match v with
  | Number n ->
      Raw.wrap_number_safe n
  | Nil ->
      Raw.wrap_nil ()
  | Boolean b ->
      Raw.wrap_boolean b
  | String s ->
      Raw.stringv s
  | Symbol s ->
      Raw.symbolv s
  | Keyword s ->
      Raw.keywordv s
  | Fiber h
  | Array h
  | Tuple h
  | Table h
  | Struct h
  | Buffer h
  | Function h
  | Cfunction h
  | Abstract h
  | Pointer h ->
      h

module Private = struct
  let of_raw = Fn.id

  let to_raw = Fn.id

  let of_table = Fn.id

  let of_function = Fn.id
end
