type t = Value.buffer

val of_string : vm:Vm.t -> string -> t

val to_string : t -> string

val push_string : t -> string -> unit

val length : t -> int
