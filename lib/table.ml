open! Core

type t = Value.table

let get t k =
  Janet_raw.table_get
    (Value.Private.of_table t |> Value.Private.to_janet)
    (Value.Private.to_janet k)
  |> Value.Private.of_janet
