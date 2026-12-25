type t = Value.table

val create : ?capacity:int -> vm:Vm.t -> unit -> t

val of_alist : vm:Vm.t -> (Value.data * Value.data) list -> t

val to_alist : t -> (Value.t * Value.t) list

val get : t -> Value.data -> Value.t

val put : t -> key:Value.data -> data:Value.data -> unit

val remove : t -> Value.data -> Value.t

val proto : t -> t option

val set_proto : t -> t option -> unit

val length : t -> int
