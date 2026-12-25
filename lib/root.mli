type t

val create : unit -> t

val drain : t -> unit

val register : t -> Raw.t -> int

val release : t -> int -> unit
