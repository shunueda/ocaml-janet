val length : [< `Array | `Tuple | `Buffer | `Table | `Struct] Handle.t -> int

val get : [< `Array | `Tuple] Handle.t -> int -> Value.t

val to_list : [< `Array | `Tuple] Handle.t -> Value.t list

val to_alist : [< `Table | `Struct] Handle.t -> (Value.t * Value.t) list
