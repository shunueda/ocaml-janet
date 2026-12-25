open! Core

type t = [`Value] Handle.t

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
  | Fiber of (fiber[@sexp.opaque])
  | String of string
  | Symbol of string
  | Keyword of string
  | Array of (array[@sexp.opaque])
  | Tuple of (tuple[@sexp.opaque])
  | Table of (table[@sexp.opaque])
  | Struct of (struct_[@sexp.opaque])
  | Buffer of (buffer[@sexp.opaque])
  | Function of (function_[@sexp.opaque])
  | Cfunction of (cfunction[@sexp.opaque])
  | Abstract of (abstract[@sexp.opaque])
  | Pointer of (pointer[@sexp.opaque])
[@@deriving sexp_of]

let to_string t = Raw.to_string (Handle.raw_exn t) |> Raw.unwrap_string

let to_string_hum t =
  Raw.pretty (Raw.buffer 0) Raw.recursion_guard Raw.pretty_oneline
    (Handle.raw_exn t)
  |> Raw.to_string |> Raw.unwrap_string

let sexp_of_t t = Sexp.Atom (to_string_hum t)

let view j : data =
  let raw = Handle.raw_exn j in
  match Raw.type_ raw with
  | Raw.Number ->
      Number (Raw.unwrap_number raw)
  | Raw.Nil ->
      Nil
  | Raw.Boolean ->
      Boolean (Raw.unwrap_boolean raw)
  | Raw.Fiber ->
      Fiber (Handle.cast j)
  | Raw.String ->
      String (Raw.unwrap_string raw)
  | Raw.Symbol ->
      Symbol (Raw.unwrap_symbol raw)
  | Raw.Keyword ->
      Keyword (Raw.unwrap_keyword raw)
  | Raw.Array ->
      Array (Handle.cast j)
  | Raw.Tuple ->
      Tuple (Handle.cast j)
  | Raw.Table ->
      Table (Handle.cast j)
  | Raw.Struct ->
      Struct (Handle.cast j)
  | Raw.Buffer ->
      Buffer (Handle.cast j)
  | Raw.Function ->
      Function (Handle.cast j)
  | Raw.Cfunction ->
      Cfunction (Handle.cast j)
  | Raw.Abstract ->
      Abstract (Handle.cast j)
  | Raw.Pointer ->
      Pointer (Handle.cast j)

let to_raw = function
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
  | Fiber h ->
      Handle.raw_exn h
  | Array h ->
      Handle.raw_exn h
  | Tuple h ->
      Handle.raw_exn h
  | Table h ->
      Handle.raw_exn h
  | Struct h ->
      Handle.raw_exn h
  | Buffer h ->
      Handle.raw_exn h
  | Function h ->
      Handle.raw_exn h
  | Cfunction h ->
      Handle.raw_exn h
  | Abstract h ->
      Handle.raw_exn h
  | Pointer h ->
      Handle.raw_exn h

let compare a b = Raw.compare (Handle.raw_exn a) (Handle.raw_exn b)

let equal a b = Raw.equals (Handle.raw_exn a) (Handle.raw_exn b)

let hash t = Raw.hash (Handle.raw_exn t)

module Private = struct
  let to_raw = to_raw
end
