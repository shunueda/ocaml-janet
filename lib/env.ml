open! Core

type t = Janet_raw.env

let create vm =
  let env = Janet_raw.core_env () in
  let table = Janet_raw.table 0 in
  let _ = Janet_raw.shim_table_set_proto table env in
  table

let dostring ~str ~source env =
  let janet = Janet_raw.janet () in
  let flag = Janet_raw.dostring env str source janet in
  match flag with
  | 0 ->
      Ok (Value.Private.of_janet janet)
  | _ ->
      let open Eval_error in
      let msg = Janet_raw.unwrap_string janet in
      if flag land Janet_raw.do_error_parse <> 0 then Error (Parse msg)
      else if flag land Janet_raw.do_error_compile <> 0 then Error (Compile msg)
      else if flag land Janet_raw.do_error_runtime <> 0 then Error (Runtime msg)
      else failwith "Unknown error. There was something seriously wrong."

let dostring_exn ~str ~source env =
  match dostring ~str ~source env with
  | Ok v ->
      v
  | Error e ->
      e |> Eval_error.to_error |> Error.raise
