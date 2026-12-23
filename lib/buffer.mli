type t = Value.buffer

val of_string : vm:Vm.t -> string -> t

val to_string : t -> string

val length : t -> int
