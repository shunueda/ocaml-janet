type t = Value.fiber

(** [Failed] is any signal other than a return or a yield, including waiting on
    the event loop. Use {!loop} for fibers that do that. *)
type step = Done of Value.t | Yielded of Value.t | Failed of Value.t
[@@deriving sexp_of]

(** A fiber that will call the function with these arguments. *)
val create : Value.function_ -> Value.data list -> t

(** Resumes the fiber, passing it a value, until it next stops. *)
val continue : t -> Value.data -> step

(** Queues the fiber on the event loop without running it. *)
val schedule : t -> unit

(** Schedules the fiber, runs the event loop until it is idle, and returns the
    fiber's result. *)
val loop : t -> (Value.t, Value.t) Result.t
