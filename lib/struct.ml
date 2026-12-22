open! Core

type t = Value.struct_

let raw = Fn.compose Value.Private.to_raw Value.Private.of_struct

let input = Fn.compose Value.Private.to_raw Value.Private.wrap

let of_alist (_ : Vm.t) pairs =
  let table = Raw.table (List.length pairs) in
  List.iter pairs ~f:(fun (k, v) -> Raw.table_put table (input k) (input v)) ;
  Raw.table_to_struct table |> Value.Private.of_raw |> Value.Private.to_struct

let get t k = Raw.get (raw t) (input k) |> Value.Private.of_raw

let length t = Raw.length (raw t)
