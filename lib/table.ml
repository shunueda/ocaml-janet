open! Core

type t = Value.table

let get t k =
  Raw.table_get
    (Value.Private.of_table t |> Value.Private.to_raw)
    (Value.Private.wrap k |> Value.Private.to_raw)
  |> Value.Private.of_raw
