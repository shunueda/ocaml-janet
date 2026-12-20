open! Core

type t = {mutable alive: bool}

let init () =
  let _ = Raw.init () in
  {alive= true}

let deinit vm =
  if not vm.alive then failwith "VM is already deinitialized" ;
  Raw.deinit () ;
  vm.alive <- false
