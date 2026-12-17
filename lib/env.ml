open! Core

type t = Janet_raw.env

let create vm =
  let env = Janet_raw.core_env () in
  let table = Janet_raw.table 0 in
  let _ = Janet_raw.shim_table_set_proto table env in
  table

let dostring ~str ~source env : Value.t =
  let janet = Janet_raw.janet () in
  let _ = Janet_raw.dostring env str source janet in
  Value.Private.of_janet janet
