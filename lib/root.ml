open! Core

type session = {table: Raw.t; mutable next_id: int; mutable pending: int list}

let current : session option ref = ref None

let key = Fn.compose Raw.wrap_number_safe Float.of_int

let with_ f =
  let table = Raw.table 0 in
  Raw.gcroot table ;
  let s = {table; next_id= 0; pending= []} in
  current := Some s ;
  Exn.protect ~f:(fun () -> f s) ~finally:(fun () -> current := None)

let is_live s = match !current with Some c -> phys_equal c s | None -> false

let drain s =
  let ids = s.pending in
  s.pending <- [] ;
  List.iter ids ~f:(fun id -> Raw.table_put s.table (key id) (Raw.wrap_nil ()))

let register raw =
  match !current with
  | Some s ->
      let id = s.next_id in
      s.next_id <- id + 1 ;
      Raw.table_put s.table (key id) raw ;
      (s, id)
  | None ->
      invalid_arg "Janet VM is not running"

let release s id = s.pending <- id :: s.pending
