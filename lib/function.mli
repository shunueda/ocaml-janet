type t = Value.function_

(** [Error] carries the value the function raised, or yielded. Use {!Fiber} for
    functions that yield. *)
val pcall : t -> Value.data list -> (Value.t, Value.t) Result.t

val pcall_exn : t -> Value.data list -> Value.t
