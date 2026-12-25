open! Base

type t = Value.table

let create ?(capacity = 0) ~vm () =
  Handle.create ~vm (fun () -> Raw.table capacity)

let get t k =
  let raw = Handle.raw_exn t in
  Raw.table_get raw (Value.Private.to_raw k) |> Handle.derive t

let put t ~key ~data =
  let raw = Handle.raw_exn t in
  Raw.table_put raw (Value.Private.to_raw key) (Value.Private.to_raw data)

let remove t k =
  let raw = Handle.raw_exn t in
  Raw.table_remove raw (Value.Private.to_raw k) |> Handle.derive t

let proto t =
  Raw.table_proto (Handle.raw_exn t) |> Option.map ~f:(Handle.derive t)

let set_proto t proto =
  let raw = Handle.raw_exn t in
  Raw.table_set_proto raw (Option.map proto ~f:Handle.raw_exn)

let length = Collection.length

let of_alist ~vm pairs =
  let t = create ~capacity:(List.length pairs) ~vm () in
  List.iter pairs ~f:(fun (key, data) -> put t ~key ~data) ;
  t

let to_alist = Collection.to_alist
