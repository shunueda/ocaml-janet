open! Core

type t = Value.buffer

let of_string ~vm s =
  let buffer = Raw.buffer (String.length s) in
  Raw.buffer_push_bytes buffer s (String.length s) ;
  buffer |> Handle.create ~vm

let length t = Raw.length (Handle.raw_exn t)

let to_string t = Raw.to_string (Handle.raw_exn t) |> Raw.unwrap_string
