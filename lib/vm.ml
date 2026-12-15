open! Core

type t = {
  mutable alive : bool
}

let init () =
  let _ = Janet_raw.init () in
  { alive = true }

let deinit vm =
  if not vm.alive then
    failwith "VM is already deinitialized";
  Janet_raw.deinit ();
  vm.alive <- false
