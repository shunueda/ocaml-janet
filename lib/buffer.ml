open! Core

type t = Value.buffer

let raw t = Value.Private.of_buffer t |> Value.Private.to_raw

let of_string ~vm:_ s =
  let buffer = Raw.buffer (String.length s) in
  Raw.buffer_push_bytes buffer s (String.length s) ;
  buffer |> Value.Private.of_raw |> Value.Private.to_buffer

let length t = Raw.length (raw t)

let to_string t = Raw.to_string (raw t) |> Raw.unwrap_string
