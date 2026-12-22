type session

val with_ : (session -> 'a) -> 'a

val is_live : session -> bool

val drain : session -> unit

val register : Raw.t -> session * int

val release : session -> int -> unit
