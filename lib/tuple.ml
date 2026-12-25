open! Core

type t = Value.tuple

let of_list ~vm items =
  Handle.create ~vm (fun () ->
      let values =
        items |> List.map ~f:Value.Private.to_raw |> Core.Array.of_list
      in
      Raw.tuple_n values (Core.Array.length values) )

let get t i =
  let raw = Handle.raw_exn t in
  Raw.get raw (Raw.wrap_number_safe (Float.of_int i)) |> Handle.derive t

let length t = Raw.length (Handle.raw_exn t)

let to_list t = List.init (length t) ~f:(get t)
