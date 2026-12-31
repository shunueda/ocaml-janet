open! Base

type 'kind t = {raw: Raw.t; vm: Vm.t; id: int}

let create ~vm fn =
  Vm.Private.check_loaded_exn vm ;
  let raw = fn () in
  let id = Root.register (Vm.Private.root vm) raw in
  let t = {raw; vm; id} in
  Stdlib.Gc.finalise (fun t -> Root.release (Vm.Private.root t.vm) t.id) t ;
  t

let derive t raw = create ~vm:t.vm (fun () -> raw)

let vm t = t.vm

let raw_exn t =
  Vm.Private.check_loaded_exn t.vm ;
  Root.drain (Vm.Private.root t.vm) ;
  t.raw

let cast t = (t : _ t :> _ t)
