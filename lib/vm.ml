(* [Core] shadows [Thread] with its deprecated module. This is the only use of
   [Thread] and we don't need core_unix (yet?) *)
let current_thread () = Thread.id (Thread.self ())

open! Core

type state = Idle | Running | Closed

type t =
  { root: Root.t
  ; core_env: Raw.t
  ; slot: Raw.vm
  ; thread: int
  ; mutable state: state }

exception Panic of string

let restoring_loaded f =
  let prev = Raw.vm_alloc () in
  Raw.vm_save prev ;
  Exn.protect ~f ~finally:(fun () -> Raw.vm_load prev ; Raw.vm_free prev)

let create () =
  restoring_loaded (fun () ->
      let _ = Raw.init () in
      let slot = Raw.vm_alloc () in
      Callback.register_exception "ocaml_janet_panic" (Panic "") ;
      Raw.setdyn "err" (Raw.wrap_boolean false) ;
      let vm =
        { root= Root.create ()
        ; core_env= Raw.core_env None
        ; thread= current_thread ()
        ; state= Idle
        ; slot }
      in
      Raw.vm_save slot ; vm )

let check_thread_exn t =
  if t.thread <> current_thread () then
    raise_s [%message "VM is in the wrong thread"]

let check_current_exn t =
  if not (Raw.equals t.core_env (Raw.core_env None)) then
    raise_s [%message "A different VM is loaded on this thread"]

let check_loaded_exn t =
  check_thread_exn t ;
  match t.state with
  | Closed ->
      raise_s [%message "VM is dead"]
  | Idle ->
      raise_s [%message "VM is not running"]
  | Running ->
      check_current_exn t

let run t f =
  check_thread_exn t ;
  match t.state with
  | Closed ->
      raise_s [%message "VM is dead"]
  | Running ->
      check_current_exn t ; f ()
  | Idle ->
      restoring_loaded (fun () ->
          Raw.vm_load t.slot ;
          t.state <- Running ;
          Exn.protect ~f ~finally:(fun () ->
              t.state <- Idle ;
              Raw.vm_save t.slot ) )

let close t =
  match t.state with
  | Closed ->
      raise_s [%message "VM is dead"]
  | Running ->
      raise_s [%message "VM is still running"]
  | Idle ->
      run t Raw.deinit ;
      t.state <- Closed ;
      Raw.vm_free t.slot

let with_ f =
  Exn.protectx (create ()) ~f:(fun vm -> run vm (fun () -> f vm)) ~finally:close

module Private = struct
  let root t = t.root

  let check_loaded_exn = check_loaded_exn
end
