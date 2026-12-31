type 'kind t

val create : vm:Vm.t -> (unit -> Raw.t) -> 'kind t

val derive : _ t -> Raw.t -> 'kind t

val vm : _ t -> Vm.t

val raw_exn : _ t -> Raw.t

val cast : _ t -> 'kind t
