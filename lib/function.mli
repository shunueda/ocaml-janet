type t = Value.function_

val pcall : t -> Value.t list -> (Value.t, Value.t) Result.t

val pcall_exn : t -> Value.t list -> Value.t
