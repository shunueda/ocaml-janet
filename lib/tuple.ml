open! Core

type t = Value.tuple

let raw t = Value.Private.of_tuple t |> Value.Private.to_raw

let input data = Value.Private.wrap data |> Value.Private.to_raw

let of_list ~vm:_ items =
  let values = items |> List.map ~f:input |> Core.Array.of_list in
  Raw.tuple_n values (Core.Array.length values)
  |> Value.Private.of_raw |> Value.Private.to_tuple

let get t i =
  Raw.get (raw t) (Raw.wrap_number_safe (Float.of_int i))
  |> Value.Private.of_raw

let length t = Raw.length (raw t)

let to_list t = List.init (length t) ~f:(get t)
