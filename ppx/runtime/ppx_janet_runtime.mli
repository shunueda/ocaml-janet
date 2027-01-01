open Janet

val hole : Value.data -> vm:Vm.t -> Value.data

val converted_hole :
  (vm:Vm.t -> 'a -> Value.data) -> 'a -> vm:Vm.t -> Value.data

val eval_function_exn :
  string -> (vm:Vm.t -> Value.data) list -> Env.t -> Value.t

val janet_of_int : vm:Vm.t -> int -> Value.data

val janet_of_string : vm:Vm.t -> string -> Value.data

val janet_of_bool : vm:Vm.t -> bool -> Value.data

val janet_of_float : vm:Vm.t -> float -> Value.data

val janet_of_list : vm:Vm.t -> f:('a -> Value.data) -> 'a list -> Value.data

val janet_of_option : vm:Vm.t -> f:('a -> Value.data) -> 'a option -> Value.data

val int_of_janet : Value.t -> int

val string_of_janet : Value.t -> string

val bool_of_janet : Value.t -> bool

val float_of_janet : Value.t -> float

val list_of_janet : f:(Value.t -> 'a) -> Value.t -> 'a list

val raise_wrong_length : Value.t -> expected:int -> _

val option_of_janet : f:(Value.t -> 'a) -> Value.t -> 'a option

val field_exn : Value.t -> string -> Value.t
