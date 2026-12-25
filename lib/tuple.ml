open! Core

type t = Value.tuple

let of_list ~vm items =
  let values =
    items |> List.map ~f:Value.Private.to_janet |> Core.Array.of_list
  in
  Raw.tuple_n values (Core.Array.length values)
  |> Value.Private.of_raw ~vm |> Value.Private.to_tuple

let get t i =
  let raw = Value.Private.(to_raw (of_tuple t)) in
  let vm = Value.Private.(vm (of_tuple t)) in
  Raw.get raw (Raw.wrap_number_safe (Float.of_int i))
  |> Value.Private.of_raw ~vm

let length t = Raw.length Value.Private.(to_raw (of_tuple t))

let to_list t = List.init (length t) ~f:(get t)
