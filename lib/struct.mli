type t = Value.struct_

val of_alist : vm:Vm.t -> (Value.data * Value.data) list -> t

val get : t -> Value.data -> Value.t

val length : t -> int
