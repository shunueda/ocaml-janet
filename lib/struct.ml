open! Core

type t = Value.struct_

let get t k =
  let raw = Handle.raw_exn t in
  Raw.get raw (Value.Private.to_raw k) |> Handle.derive t

let length t = Raw.length (Handle.raw_exn t)

let of_alist ~vm pairs =
  Handle.create ~vm (fun () ->
      let table = Raw.table (List.length pairs) in
      List.iter pairs ~f:(fun (k, v) ->
          Raw.table_put table (Value.Private.to_raw k) (Value.Private.to_raw v) ) ;
      Raw.table_to_struct table )

let to_alist t =
  let raw = Handle.raw_exn t in
  let rec aux curr acc =
    let next = Raw.next raw curr in
    if Raw.equals next (Raw.wrap_nil ()) then acc
    else
      let k = Handle.derive t next in
      let v = Raw.get raw next |> Handle.derive t in
      (aux [@tailcall]) next ((k, v) :: acc)
  in
  aux (Raw.wrap_nil ()) []
