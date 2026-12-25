open! Core

type t = Value.table

let create ?(capacity = 0) ~vm () =
  Handle.create ~vm (fun () -> Raw.table capacity)

let get t k =
  let raw = Handle.raw_exn t in
  Raw.table_get raw (Value.Private.to_raw k) |> Handle.derive t

let put t ~key ~data =
  let raw = Handle.raw_exn t in
  Raw.table_put raw (Value.Private.to_raw key) (Value.Private.to_raw data)

let length t = Raw.length (Handle.raw_exn t)

let of_alist ~vm pairs =
  let t = create ~capacity:(List.length pairs) ~vm () in
  List.iter pairs ~f:(fun (key, data) -> put t ~key ~data) ;
  t
