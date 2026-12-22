type t = Value.table

val create : ?capacity:int -> Vm.t -> t

val of_alist : Vm.t -> (Value.data * Value.data) list -> t

val get : t -> Value.data -> Value.t

val put : t -> Value.data -> Value.data -> unit

val length : t -> int
