open! Core

type t = Value.tuple

let raw t = Value.Private.of_tuple t |> Value.Private.to_raw

let get t i =
  Raw.get (raw t) (Raw.wrap_number_safe (Float.of_int i))
  |> Value.Private.of_raw

let length t = Raw.length (raw t)
