type t = Value.fiber

val create : Value.function_ -> Value.data list -> t

val loop : t -> (Value.t, Value.t) Result.t
