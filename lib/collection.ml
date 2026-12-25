open! Base

let length t = Raw.length (Handle.raw_exn t)

let get t i =
  let raw = Handle.raw_exn t in
  Raw.get raw (Raw.wrap_number_safe (Float.of_int i)) |> Handle.derive t

let to_list t = List.init (length t) ~f:(get t)

let to_alist t =
  let raw = Handle.raw_exn t in
  let nil = Raw.wrap_nil () in
  let rec aux curr acc =
    let next = Raw.next raw curr in
    if Raw.equals next nil then acc
    else
      let k = Handle.derive t next in
      let v = Raw.get raw next |> Handle.derive t in
      (aux [@tailcall]) next ((k, v) :: acc)
  in
  aux nil []
