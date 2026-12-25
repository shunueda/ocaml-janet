open! Core

type t = Value.table

let create ?(capacity = 0) ~vm () =
  Raw.table capacity |> Value.Private.of_raw ~vm |> Value.Private.to_table

let get t k =
  let raw = Value.Private.(to_raw (of_table t)) in
  let vm = Value.Private.(vm (of_table t)) in
  Raw.table_get raw (Value.Private.to_janet k) |> Value.Private.of_raw ~vm

let put t ~key ~data =
  let raw = Value.Private.(to_raw (of_table t)) in
  Raw.table_put raw (Value.Private.to_janet key) (Value.Private.to_janet data)

let length t = Raw.length Value.Private.(to_raw (of_table t))

let of_alist ~vm pairs =
  let t = create ~capacity:(List.length pairs) ~vm () in
  List.iter pairs ~f:(fun (key, data) -> put t ~key ~data) ;
  t
