type t

exception Panic of string

val with_ : (t -> 'a) -> 'a

module Private : sig
  val root : t -> Root.t

  val is_alive : t -> bool
end
