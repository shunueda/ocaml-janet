open! Core

type t = Value.table

type error = Parse of string | Compile of string | Runtime of string
[@@deriving sexp_of]

let dostring env ?source str =
  let raw = Value.Private.(to_raw (of_table env)) in
  let vm = Value.Private.(vm (of_table env)) in
  let janet = Raw.wrap_nil () in
  (* OCaml string may contain NUL byte, so safer to use API with explicit
     length *)
  let flag = Raw.dobytes raw str (String.length str) source janet in
  match flag with
  | 0 ->
      Ok (Value.Private.of_raw ~vm janet)
  | _ ->
      let msg = janet |> Raw.to_string |> Raw.unwrap_string in
      if flag land Raw.do_error_parse <> 0 then Error (Parse msg)
      else if flag land Raw.do_error_compile <> 0 then Error (Compile msg)
      else if flag land Raw.do_error_runtime <> 0 then Error (Runtime msg)
      else failwith "Unknown error. There was something seriously wrong."

let dostring_exn env ?source str =
  match dostring env ?source str with
  | Ok v ->
      v
  | Error e ->
      raise_s [%sexp (e : error)]

let create ~vm =
  let env =
    match Raw.core_env None |> Value.Private.of_raw ~vm |> Value.view with
    | Table t ->
        t
    | _ ->
        raise_s [%message "Janet core env is not a table"]
  in
  match dostring_exn env "(make-env)" |> Value.view with
  | Table t ->
      t
  | _ ->
      raise_s [%message "(make-env) did not return a table"]

let lookup env name =
  let raw = Value.Private.(to_raw (of_table env)) in
  let vm = Value.Private.(vm (of_table env)) in
  let out = Raw.wrap_nil () in
  match Raw.resolve raw (Raw.symbolv name (String.length name)) out with
  | Binding_none ->
      None
  | Binding_var ->
      Some (Raw.array_peek out |> Value.Private.of_raw ~vm)
  | Binding_def | Binding_macro | Binding_dynamic_def | Binding_dynamic_macro ->
      Some (Value.Private.of_raw ~vm out)

let define env ?doc name v =
  let raw = Value.Private.(to_raw (of_table env)) in
  Raw.def raw name (Value.Private.to_janet v) doc
