type t

exception Panic of string

val with_ : (t -> 'a) -> 'a

val create : unit -> t

val run : t -> (unit -> 'a) -> 'a

val close : t -> unit

module Private : sig
  val root : t -> Root.t

  val check_loaded_exn : t -> unit
end
