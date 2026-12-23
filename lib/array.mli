type t = Value.array

val create : ?capacity:int -> Vm.t -> t

val of_list : Vm.t -> Value.data list -> t

val push : t -> Value.data -> unit

val get : t -> int -> Value.t

val length : t -> int

val to_list : t -> Value.t list

val set : t -> int -> Value.data -> unit
