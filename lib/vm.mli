(** A Janet VM. Usable only on the thread that created it *)
type t

(** Raised when a Janet operation called from OCaml fails. Carries Janet's error
    message. *)
exception Panic of string

(** Creates a VM, runs the function in it, then closes it. *)
val with_ : (t -> 'a) -> 'a

(** Creates a VM without running it. Must be closed with {!close}. *)
val create : unit -> t

(** Makes the VM the current one on this thread while the function runs. *)
val run : t -> (unit -> 'a) -> 'a

(** Frees the VM. Its values are unusable afterwards. *)
val close : t -> unit

module Private : sig
  val root : t -> Root.t

  val check_loaded_exn : t -> unit
end
