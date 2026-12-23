type t

exception Panic of string

val with_ : (t -> 'a) -> 'a
