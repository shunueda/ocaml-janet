open! Core

type t = Janet_raw.janet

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

let view j : view =
  match Janet_raw.type_ j with
  | Janet_raw.Number ->
      Number (Janet_raw.unwrap_number j)
  | Janet_raw.Nil ->
      Nil
  | Janet_raw.Boolean ->
      Boolean (Janet_raw.unwrap_boolean j)
  | Janet_raw.Fiber ->
      Fiber j
  | Janet_raw.String ->
      String (Janet_raw.unwrap_string j)
  | Janet_raw.Symbol ->
      Symbol (Janet_raw.unwrap_symbol j)
  | Janet_raw.Keyword ->
      Keyword (Janet_raw.unwrap_keyword j)
  | Janet_raw.Array ->
      Array j
  | Janet_raw.Tuple ->
      Tuple j
  | Janet_raw.Table ->
      Table j
  | Janet_raw.Struct ->
      Struct j
  | Janet_raw.Buffer ->
      Buffer j
  | Janet_raw.Function ->
      Function j
  | Janet_raw.Cfunction ->
      Cfunction j
  | Janet_raw.Abstract ->
      Abstract j
  | Janet_raw.Pointer ->
      Pointer j

let wrap (v : view) =
  match v with
  | Number n ->
      Janet_raw.wrap_number_safe n
  | Nil ->
      Janet_raw.wrap_nil ()
  | Boolean b ->
      Janet_raw.wrap_boolean b
  | String s ->
      Janet_raw.stringv s
  | Symbol s ->
      Janet_raw.symbolv s
  | Keyword s ->
      Janet_raw.keywordv s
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

let table_get t k = Janet_raw.table_get t k

module Private = struct
  let of_janet j = j

  let to_janet v = v

  let of_table v = v
end
