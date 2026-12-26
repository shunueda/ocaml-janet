open! Base

type t = Value.fiber

let create f args =
  let raw = Handle.raw_exn f in
  let args = Array.of_list_map args ~f:Value.Private.to_raw in
  match Raw.fiber raw 0 (Array.length args) args with
  | Some fiber ->
      Handle.derive f fiber
  | None ->
      raise_s [%message "arity mismatch"]

let loop t =
  let raw = Handle.raw_exn t in
  match Raw.current_fiber () with
  | Some _ ->
      raise_s [%message "Janet is already running"]
  | None ->
      let status = Raw.loop_fiber raw in
      let last_value = Raw.get raw (Value.Private.to_raw (Number 0.)) in
      let value = Handle.derive t last_value in
      if status = Raw.status_dead then Ok value else Error value
