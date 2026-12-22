open! Core

type t = Value.table

let raw t = Value.Private.of_table t |> Value.Private.to_raw

let input data = Value.Private.wrap data |> Value.Private.to_raw

let create ?(capacity = 0) _ =
  Raw.table capacity |> Value.Private.of_raw |> Value.Private.to_table

let get t k = Raw.table_get (raw t) (input k) |> Value.Private.of_raw

let put t k v = Raw.table_put (raw t) (input k) (input v)

let length t = Raw.length (raw t)

let of_alist vm pairs =
  let t = create ~capacity:(List.length pairs) vm in
  List.iter pairs ~f:(fun (k, v) -> put t k v) ;
  t
