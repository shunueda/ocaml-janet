type t = Value.struct_

val get : t -> Value.data -> Value.t

val length : t -> int

val of_alist : vm:Vm.t -> (Value.data * Value.data) list -> t

val to_alist : t -> (Value.t * Value.t) list
