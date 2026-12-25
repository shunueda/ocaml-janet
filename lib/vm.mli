type t

exception Panic of string

val with_ : (t -> 'a) -> 'a

module Private : sig
  val root : t -> Root.t

  val check_exn : t -> unit
end
