open! Core

type t = Value.table

type error = Parse of string | Compile of string | Runtime of string
[@@deriving sexp_of]

let dostring ~str ~source env =
  let janet = Raw.wrap_nil () in
  let e = Value.Private.of_table env |> Value.Private.to_raw in
  let flag = Raw.dostring e str source janet in
  match flag with
  | 0 ->
      Ok (Value.Private.of_raw janet)
  | _ ->
      let msg = janet |> Raw.to_string |> Raw.unwrap_string in
      if flag land Raw.do_error_parse <> 0 then Error (Parse msg)
      else if flag land Raw.do_error_compile <> 0 then Error (Compile msg)
      else if flag land Raw.do_error_runtime <> 0 then Error (Runtime msg)
      else failwith "Unknown error. There was something seriously wrong."

let dostring_exn ~str ~source env =
  match dostring ~str ~source env with
  | Ok v ->
      v
  | Error e ->
      raise_s [%sexp (e : error)]

let create vm =
  let env =
    match Raw.core_env () |> Value.Private.of_raw |> Value.view with
    | Table t ->
        t
    | _ ->
        raise_s [%message "Janet core env is not a table"]
  in
  match dostring_exn ~str:"(make-env)" ~source:"main" env |> Value.view with
  | Table t ->
      t
  | _ ->
      raise_s [%message "(make-env) did not return a table"]

let lookup env name =
  let out = Raw.wrap_nil () in
  match
    Raw.resolve Value.Private.(of_table env |> to_raw) (Raw.symbolv name) out
  with
  | Binding_none ->
      None
  | Binding_var ->
      Some (Raw.array_peek out |> Value.Private.of_raw)
  | Binding_def | Binding_macro | Binding_dynamic_def | Binding_dynamic_macro ->
      Some (Value.Private.of_raw out)

let define ?doc env name v =
  Value.Private.(Raw.def (of_table env |> to_raw) name (wrap v |> to_raw) doc)
