type t = Value.fiber

type step = Done of Value.t | Yielded of Value.t | Failed of Value.t
[@@deriving sexp_of]

val create : Value.function_ -> Value.data list -> t

val continue : t -> Value.data -> step

val schedule : t -> unit

val loop : t -> (Value.t, Value.t) Result.t
