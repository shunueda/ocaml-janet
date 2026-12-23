open! Core

type t = Root.session

let running = ref false

let with_ f =
  if !running then invalid_arg "a Janet VM is already running" ;
  running := true ;
  let _ = Raw.init () in
  Callback.register_exception "ocaml_janet_panic" (Raw.Panic (Raw.wrap_nil ())) ;
  Exn.protect
    ~f:(fun () -> Root.with_ f)
    ~finally:(fun () ->
      Raw.deinit () ;
      running := false )
