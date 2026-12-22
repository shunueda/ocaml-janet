type t = Value.function_

val pcall : t -> Value.data list -> (Value.t, Value.t) Result.t

val pcall_exn : t -> Value.data list -> Value.t
