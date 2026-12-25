open! Core

type t = Value.array

let create ?(capacity = 0) ~vm () =
  Raw.array capacity |> Value.Private.of_raw ~vm |> Value.Private.to_array

let push t data =
  let raw = Value.Private.(to_raw (of_array t)) in
  Raw.array_push raw (Value.Private.to_janet data)

let of_list ~vm items =
  let t = create ~capacity:(List.length items) ~vm () in
  List.iter items ~f:(push t) ;
  t

let get t i =
  let raw = Value.Private.(to_raw (of_array t)) in
  let vm = Value.Private.(vm (of_array t)) in
  Raw.get raw (Raw.wrap_number_safe (Float.of_int i))
  |> Value.Private.of_raw ~vm

let length t = Raw.length Value.Private.(to_raw (of_array t))

let to_list t = List.init (length t) ~f:(get t)

let set t i data =
  let raw = Value.Private.(to_raw (of_array t)) in
  Raw.put raw
    (Raw.wrap_number_safe (Float.of_int i))
    (Value.Private.to_janet data)
