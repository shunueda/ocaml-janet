open! Core

type t = Root.session

exception Panic of string

let running = ref false

let with_ f =
  if !running then invalid_arg "a Janet VM is already running" ;
  running := true ;
  let _ = Raw.init () in
  Callback.register_exception "ocaml_janet_panic" (Panic "") ;
  Raw.setdyn "err" (Raw.wrap_boolean false) ;
  Exn.protect
    ~f:(fun () -> Root.with_ f)
    ~finally:(fun () ->
      Raw.deinit () ;
      running := false )
