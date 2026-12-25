open! Core

type t = Value.tuple

let of_list ~vm items =
  Handle.create ~vm (fun () ->
      let values = Array.of_list_map items ~f:Value.Private.to_raw in
      Raw.tuple_n values (Array.length values) )

let get = Collection.get

let length = Collection.length

let to_list = Collection.to_list
