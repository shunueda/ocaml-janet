open! Core

type t = {mutable alive: bool}

let with_ f =
  let _ = Raw.init () in
  let vm = {alive= true} in
  Exn.protect ~f:(fun () -> f vm) ~finally:Raw.deinit
