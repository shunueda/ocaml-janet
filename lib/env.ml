open! Base

type t = Value.table

type error = Parse of string | Compile of string | Runtime of Value.t
[@@deriving sexp_of]

let vm = Handle.vm

let dostring env ?source str =
  let raw = Handle.raw_exn env in
  let janet = Raw.wrap_nil () in
  (* OCaml string may contain NUL byte, so safer to use API with explicit
     length *)
  let flag = Raw.dobytes raw str (String.length str) source janet in
  let value = Handle.derive env janet in
  (* Janet never sets multiple flags *)
  match flag with
  | 0 ->
      Ok value
  | _ when flag = Raw.do_error_parse ->
      Error (Parse (Value.to_string value))
  | _ when flag = Raw.do_error_compile ->
      Error (Compile (Value.to_string value))
  | _ when flag = Raw.do_error_runtime ->
      Error (Runtime value)
  | _ ->
      raise_s [%message "Unknown Janet error" (flag : int)]

let dostring_exn env ?source str =
  match dostring env ?source str with
  | Ok v ->
      v
  | Error e ->
      raise_s [%sexp (e : error)]

let create ~vm =
  let env = Handle.create ~vm (fun () -> Raw.core_env None) in
  match dostring_exn env "(make-env)" |> Value.view with
  | Table t ->
      t
  | _ ->
      raise_s [%message "(make-env) did not return a table"]

let lookup env name =
  let raw = Handle.raw_exn env in
  let out = Raw.wrap_nil () in
  match Raw.resolve raw (Value.Private.to_raw (Symbol name)) out with
  | Binding_none ->
      None
  | Binding_var ->
      Some (Raw.array_peek out |> Handle.derive env)
  | Binding_def | Binding_macro | Binding_dynamic_def | Binding_dynamic_macro ->
      Some (Handle.derive env out)

let define env ?doc name v =
  let raw = Handle.raw_exn env in
  Raw.def raw name (Value.Private.to_raw v) doc
