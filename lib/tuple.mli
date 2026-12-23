type t = Value.tuple

val of_list : vm:Vm.t -> Value.data list -> t

val get : t -> int -> Value.t

val length : t -> int

val to_list : t -> Value.t list
