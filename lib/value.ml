open! Core

type t = {raw: Raw.t; vm: Vm.t; id: int}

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

let of_raw ~vm raw =
  let id = Root.register (Vm.Private.root vm) raw in
  let t = {raw; vm; id} in
  Gc.Expert.add_finalizer_exn t (fun t ->
      Root.release (Vm.Private.root t.vm) t.id ) ;
  t

let to_raw t =
  if not (Vm.Private.is_alive t.vm) then invalid_arg "stale Janet value" ;
  Root.drain (Vm.Private.root t.vm) ;
  t.raw

let to_string t = Raw.to_string (to_raw t) |> Raw.unwrap_string

let to_string_hum t =
  Raw.pretty (Raw.buffer 0) Raw.recursion_guard Raw.pretty_oneline (to_raw t)
  |> Raw.to_string |> Raw.unwrap_string

let sexp_of_t t = Sexp.Atom (to_string_hum t)

let view j : data =
  let raw = to_raw j in
  match Raw.type_ raw with
  | Raw.Number ->
      Number (Raw.unwrap_number raw)
  | Raw.Nil ->
      Nil
  | Raw.Boolean ->
      Boolean (Raw.unwrap_boolean raw)
  | Raw.Fiber ->
      Fiber j
  | Raw.String ->
      String (Raw.unwrap_string raw)
  | Raw.Symbol ->
      Symbol (Raw.unwrap_symbol raw)
  | Raw.Keyword ->
      Keyword (Raw.unwrap_keyword raw)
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

let to_janet (v : data) =
  match v with
  | Number n ->
      Raw.wrap_number_safe n
  | Nil ->
      Raw.wrap_nil ()
  | Boolean b ->
      Raw.wrap_boolean b
  | String s ->
      Raw.stringv s (String.length s)
  | Symbol s ->
      Raw.symbolv s (String.length s)
  | Keyword s ->
      Raw.keywordv s (String.length s)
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
      to_raw h

module Private = struct
  let of_raw = of_raw

  let vm t = t.vm

  let to_raw = to_raw

  let to_janet = to_janet

  let of_table = Fn.id

  let to_table = Fn.id

  let of_function = Fn.id

  let of_array = Fn.id

  let to_array = Fn.id

  let of_tuple = Fn.id

  let to_tuple = Fn.id

  let of_struct = Fn.id

  let to_struct = Fn.id

  let of_buffer = Fn.id

  let to_buffer = Fn.id
end
