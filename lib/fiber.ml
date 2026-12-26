open! Base

type t = Value.fiber

type step = Done of Value.t | Yielded of Value.t | Failed of Value.t
[@@deriving sexp_of]

let create f args =
  let raw = Handle.raw_exn f in
  let args = Array.of_list_map args ~f:Value.Private.to_raw in
  match Raw.fiber raw 0 (Array.length args) args with
  | Some fiber ->
      Handle.derive f fiber
  | None ->
      raise_s [%message "arity mismatch"]

let continue t x =
  let raw = Handle.raw_exn t in
  let out = Raw.wrap_nil () in
  let signal = Raw.continue raw (Value.Private.to_raw x) out in
  let value = Handle.derive t out in
  match signal with
  | _ when signal = Raw.signal_ok ->
      Done value
  | _ when signal = Raw.signal_yield ->
      Yielded value
  | _ ->
      Failed value

let schedule t =
  let raw = Handle.raw_exn t in
  Raw.schedule raw (Raw.wrap_nil ())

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
