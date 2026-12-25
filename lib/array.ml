open! Core

type t = Value.array

let create ?(capacity = 0) ~vm () =
  Handle.create ~vm (fun () -> Raw.array capacity)

let push t data =
  let raw = Handle.raw_exn t in
  Raw.array_push raw (Value.Private.to_raw data)

let pop t = Raw.array_pop (Handle.raw_exn t) |> Handle.derive t

let of_list ~vm items =
  let t = create ~capacity:(List.length items) ~vm () in
  List.iter items ~f:(push t) ;
  t

let get = Collection.get

let length = Collection.length

let to_list = Collection.to_list

let set t i data =
  let raw = Handle.raw_exn t in
  Raw.put raw
    (Raw.wrap_number_safe (Float.of_int i))
    (Value.Private.to_raw data)
