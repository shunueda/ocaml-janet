open! Core

type t = Value.array

let raw t = Value.Private.of_array t |> Value.Private.to_raw

let input data = Value.Private.wrap data |> Value.Private.to_raw

let create ?(capacity = 0) ~vm:_ () =
  Raw.array capacity |> Value.Private.of_raw |> Value.Private.to_array

let push t data = Raw.array_push (raw t) (input data)

let of_list ~vm items =
  let t = create ~capacity:(List.length items) ~vm () in
  List.iter items ~f:(push t) ;
  t

let get t i =
  Raw.get (raw t) (Raw.wrap_number_safe (Float.of_int i))
  |> Value.Private.of_raw

let length t = Raw.length (raw t)

let to_list t = List.init (length t) ~f:(get t)

let set t i data =
  Raw.put (raw t) (Raw.wrap_number_safe (Float.of_int i)) (input data)
