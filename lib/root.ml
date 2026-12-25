open! Base

type t = {table: Raw.t; mutable next_id: int; mutable pending: int list}

let key = Fn.compose Raw.wrap_number_safe Float.of_int

let create () =
  let table = Raw.table 0 in
  Raw.gcroot table ;
  {table; next_id= 0; pending= []}

let drain s =
  let ids = s.pending in
  s.pending <- [] ;
  List.iter ids ~f:(fun id -> Raw.table_put s.table (key id) (Raw.wrap_nil ()))

let register s raw =
  let id = s.next_id in
  s.next_id <- id + 1 ;
  Raw.table_put s.table (key id) raw ;
  id

let release s id = s.pending <- id :: s.pending
