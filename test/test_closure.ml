open! Core

let%expect_test "errors" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  Janet.Env.define env "fail"
    (Janet.Closure.create ~vm (fun _ -> failwith "boom")) ;
  Janet.Env.define env "raise"
    (Janet.Closure.create ~vm (fun _ ->
         raise (Janet.Closure.Error (Keyword "boom")) ) ) ;
  Janet.Env.dostring_exn env "[(protect (fail)) (protect (raise))]"
  |> Janet.Value.to_string_hum |> print_endline ;
  [%expect {| ((false "(Failure boom)") (false :boom)) |}]

let%expect_test "callback arguments are rooted" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let kept = ref [] in
  Janet.Env.define env "keep"
    (Janet.Closure.create ~vm (fun args ->
         kept := args ;
         Nil ) ) ;
  let (_ : Janet.Value.t) =
    Janet.Env.dostring_exn env "(keep @{:a 1}) (gccollect)"
  in
  print_s [%sexp (!kept : Janet.Value.t list)] ;
  [%expect {| ("@{:a 1}") |}]

let%expect_test "released when Janet drops it" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  let () =
    let marker = ref () in
    Gc.Expert.add_finalizer_exn marker (fun _ -> print_endline "released") ;
    ignore
      ( Janet.Closure.create ~vm (fun _ -> Gc.keep_alive marker ; Nil)
        : Janet.Value.data )
  in
  Gc.full_major () ;
  print_endline "dropped by OCaml" ;
  let (_ : Janet.Value.t) = Janet.Env.dostring_exn env "(gccollect)" in
  Gc.full_major () ; [%expect {|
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
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  define_bad_set vm env ;
  Janet.Env.define env "outer"
    (Janet.Closure.create ~vm (fun _ ->
         Janet.Value.view (Janet.Env.dostring_exn env "(bad-set)") ) ) ;
  Janet.Env.dostring_exn env "[(bad-set) (outer) :after]"
  |> Janet.Value.to_string_hum |> print_endline ;
  [%expect {| ("caught" "caught" :after) |}]

let%test_unit "many panics inside callbacks with GC on both sides" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  define_bad_set vm env ;
  for _ = 1 to 500 do
    let (_ : Janet.Value.t) =
      Janet.Env.dostring_exn env "(bad-set) (gccollect)"
    in
    Gc.full_major ()
  done
