open! Core

type 'kind t = {raw: Raw.t; vm: Vm.t; id: int}

let create ~vm raw =
  let id = Root.register (Vm.Private.root vm) raw in
  let t = {raw; vm; id} in
  Gc.Expert.add_finalizer_exn t (fun t ->
      Root.release (Vm.Private.root t.vm) t.id ) ;
  t

let derive t raw = create ~vm:t.vm raw

let raw_exn t =
  if not (Vm.Private.is_alive t.vm) then invalid_arg "stale Janet value" ;
  Root.drain (Vm.Private.root t.vm) ;
  t.raw

let cast t = (t : _ t :> _ t)
