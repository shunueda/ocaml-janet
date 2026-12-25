open! Core

type t = Value.struct_

let of_alist ~vm pairs =
  let table = Raw.table (List.length pairs) in
  List.iter pairs ~f:(fun (k, v) ->
      Raw.table_put table (Value.Private.to_janet k) (Value.Private.to_janet v) ) ;
  Raw.table_to_struct table |> Value.Private.of_raw ~vm
  |> Value.Private.to_struct

let get t k =
  let raw = Value.Private.(to_raw (of_struct t)) in
  let vm = Value.Private.(vm (of_struct t)) in
  Raw.get raw (Value.Private.to_janet k) |> Value.Private.of_raw ~vm

let length t = Raw.length Value.Private.(to_raw (of_struct t))
