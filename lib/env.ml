open! Core

type t = Value.table

let dostring ~str ~source env =
  let janet = Janet_raw.wrap_nil () in
  let e = Value.Private.of_table env |> Value.Private.to_janet in
  let flag = Janet_raw.dostring e str source janet in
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

let create vm =
  let env =
    match Janet_raw.core_env () |> Value.Private.of_janet |> Value.view with
    | Table t ->
        t
    | _ ->
        failwith "something seriously wrong"
  in
  match dostring_exn ~str:"(make-env)" ~source:"main" env |> Value.view with
  | Table t ->
      t
  | _ ->
      failwith "unexpected"
