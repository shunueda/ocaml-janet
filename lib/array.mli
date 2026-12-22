type t = Value.array

val create : ?capacity:int -> Vm.t -> t

val push : t -> Value.data -> unit

val get : t -> int -> Value.t

val length : t -> int
