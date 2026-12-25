open! Core

type t = Value.buffer

let of_string ~vm s =
  let buffer = Raw.buffer (String.length s) in
  Raw.buffer_push_bytes buffer s (String.length s) ;
  buffer |> Value.Private.of_raw ~vm |> Value.Private.to_buffer

let length t = Raw.length Value.Private.(to_raw (of_buffer t))

let to_string t =
  Raw.to_string Value.Private.(to_raw (of_buffer t)) |> Raw.unwrap_string
