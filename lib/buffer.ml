open! Core

type t = Value.buffer

let of_string ~vm s =
  Handle.create ~vm (fun () ->
      let buffer = Raw.buffer (String.length s) in
      Raw.buffer_push_bytes buffer s (String.length s) ;
      buffer )

let push_string t s =
  let raw = Handle.raw_exn t in
  Raw.buffer_push_bytes raw s (String.length s)

let length t = Raw.length (Handle.raw_exn t)

let to_string t = Raw.to_string (Handle.raw_exn t) |> Raw.unwrap_string
