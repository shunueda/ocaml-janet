(** Raise inside a closure to fail with a Janet value, like Janet's [error]. *)
exception Error of Value.data

(** Makes an OCaml function callable from Janet. If it raises anything other
    than {!Error}, Janet gets the exception's text as a string error. *)
val create : vm:Vm.t -> (Value.t list -> Value.data) -> Value.data
