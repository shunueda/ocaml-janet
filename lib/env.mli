open! Base

(** A Janet environment table, which holds bindings. *)
type t

(** [Runtime] carries the value passed to Janet's [error]. *)
type error = Parse of string | Compile of string | Runtime of Value.t
[@@deriving sexp_of]

(** Creates a new environment table. It inherits bindings from the core
    environment, but new bindings will not pollute the core environment. *)
val create : vm:Vm.t -> t

(** The VM that the environment was created in. *)
val vm : t -> Vm.t

(** Evaluates every form, runs the event loop until it is idle, and returns the
    last value. [source] is an arbitrary name used in error messages. *)
val dostring : t -> ?source:string -> string -> (Value.t, error) Result.t

val dostring_exn : t -> ?source:string -> string -> Value.t

val lookup : t -> string -> Value.t option

(** Binds a name, replacing any earlier binding. *)
val define : t -> ?doc:string -> string -> Value.data -> unit
