open! Core

type t

val create : Vm.t -> t

val dostring : str:string -> source:string -> t -> int
