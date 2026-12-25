open! Core

type t = {root: Root.t; core_env: Raw.t; thread: int; mutable alive: bool}

exception Panic of string

let current_thread () = Core_thread.(self () |> id)

let with_ f =
  let prev = Raw.vm_alloc () in
  Raw.vm_save prev ;
  let _ = Raw.init () in
  Exn.protect
    ~f:(fun () ->
      Callback.register_exception "ocaml_janet_panic" (Panic "") ;
      Raw.setdyn "err" (Raw.wrap_boolean false) ;
      let t =
        { root= Root.create ()
        ; core_env= Raw.core_env None
        ; thread= current_thread ()
        ; alive= true }
      in
      Exn.protect ~f:(fun () -> f t) ~finally:(fun () -> t.alive <- false) )
    ~finally:(fun () -> Raw.deinit () ; Raw.vm_load prev ; Raw.vm_free prev)

module Private = struct
  let root t = t.root

  let check_exn t =
    if not t.alive then raise_s [%message "VM is dead"]
    else if t.thread <> current_thread () then
      raise_s [%message "VM is in the wrong thread"]
    else if not (Raw.equals t.core_env (Raw.core_env None)) then
      raise_s [%message "A different VM is loaded on this thread"]
end
