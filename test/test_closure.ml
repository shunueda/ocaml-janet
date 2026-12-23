open! Core
open! Import

let%expect_test "called from Janet" =
  let@ vm, env = with_env in
  Janet.Env.define env "count"
    (Janet.Closure.create ~vm (fun args ->
         Number (Float.of_int (List.length args)) ) ) ;
  print_value (eval env "(count 1 2 3)") ;
  [%expect {| 3 |}]

let%expect_test "errors" =
  let@ vm, env = with_env in
  Janet.Env.define env "fail"
    (Janet.Closure.create ~vm (fun _ -> failwith "boom")) ;
  Janet.Env.define env "raise"
    (Janet.Closure.create ~vm (fun _ ->
         raise (Janet.Closure.Error (Keyword "boom")) ) ) ;
  print_endline
    (Janet.Value.to_string_hum
       (eval env "[(protect (fail)) (protect (raise))]") ) ;
  [%expect {| ((false "(Failure boom)") (false :boom)) |}]

let%expect_test "callback arguments are rooted" =
  let@ vm, env = with_env in
  let kept = ref [] in
  Janet.Env.define env "keep"
    (Janet.Closure.create ~vm (fun args ->
         kept := args ;
         Nil ) ) ;
  let _ = eval env "(keep @{:a 1}) (gccollect)" in
  print_s [%sexp (!kept : Janet.Value.t list)] ;
  [%expect {| ("@{:a 1}") |}]

let%expect_test "released when Janet drops it" =
  let@ vm, env = with_env in
  let () =
    let marker = ref () in
    Gc.Expert.add_finalizer_exn marker (fun _ -> print_endline "released") ;
    ignore
      ( Janet.Closure.create ~vm (fun _ ->
            ignore (Sys.opaque_identity marker : unit ref) ;
            Nil )
        : Janet.Value.data )
  in
  Gc.full_major () ;
  print_endline "dropped by OCaml" ;
  let _ = eval env "(gccollect)" in
  Gc.full_major () ;
  [%expect
    {|
                       dropped by OCaml
                       released
                       |}]

let define_bad_set vm env =
  let array = Janet.Array.create ~vm () in
  Janet.Env.define env "bad-set"
    (Janet.Closure.create ~vm (fun _ ->
         match Janet.Array.set array (-1) Nil with
         | () ->
             String "no error"
         | exception Janet.Vm.Panic _ ->
             String "caught" ) )

let%expect_test "a Vm.Panic caught inside a callback leaves Janet usable" =
  let@ vm, env = with_env in
  define_bad_set vm env ;
  Janet.Env.define env "outer"
    (Janet.Closure.create ~vm (fun _ -> Janet.Value.view (eval env "(bad-set)"))) ;
  print_endline
    (Janet.Value.to_string_hum (eval env "[(bad-set) (outer) :after]")) ;
  [%expect {| ("caught" "caught" :after) |}]

let%test_unit "many panics inside callbacks with GC on both sides" =
  let@ vm, env = with_env in
  define_bad_set vm env ;
  for _ = 1 to 500 do
    let _ = eval env "(bad-set) (gccollect)" in
    Gc.full_major ()
  done
