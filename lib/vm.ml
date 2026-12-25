open! Core

type t = {root: Root.t; mutable alive: bool}

exception Panic of string

let with_ f =
  let prev = Raw.vm_alloc () in
  Raw.vm_save prev ;
  let _ = Raw.init () in
  Exn.protect
    ~f:(fun () ->
      Callback.register_exception "ocaml_janet_panic" (Panic "") ;
      Raw.setdyn "err" (Raw.wrap_boolean false) ;
      let t = {root= Root.create (); alive= true} in
      Exn.protect ~f:(fun () -> f t) ~finally:(fun () -> t.alive <- false) )
    ~finally:(fun () -> Raw.deinit () ; Raw.vm_load prev ; Raw.vm_free prev)

module Private = struct
  let root t = t.root

  let is_alive t = t.alive
end
