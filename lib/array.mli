type t = Value.array

val create : ?capacity:int -> vm:Vm.t -> unit -> t

val of_list : vm:Vm.t -> Value.data list -> t

val push : t -> Value.data -> unit

val pop : t -> Value.t

val get : t -> int -> Value.t

val length : t -> int

val to_list : t -> Value.t list

val set : t -> int -> Value.data -> unit
