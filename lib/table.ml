open! Core

type t = Value.table

let get t k =
  Raw.table_get
    (Value.Private.of_table t |> Value.Private.to_raw)
    (Value.Private.to_raw k)
  |> Value.Private.of_raw
