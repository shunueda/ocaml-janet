open! Core
open! Expect_test_helpers_core
open Janet

let%expect_test "an OCaml exception becomes a Janet error" =
  Vm.with_
  @@ fun vm ->
  let env = Env.create ~vm in
  Env.define env "fail" (Closure.create ~vm (fun _ -> failwith "boom")) ;
  print_s [%sexp (Env.dostring_exn env "(protect (fail))" : Value.t)] ;
  [%expect {| "(false \"(Failure boom)\")" |}]

let%expect_test "Closure.Error carries a Janet value" =
  Vm.with_
  @@ fun vm ->
  let env = Env.create ~vm in
  Env.define env "fail"
    (Closure.create ~vm (fun _ -> raise (Closure.Error (Keyword "boom")))) ;
  print_s [%sexp (Env.dostring_exn env "(protect (fail))" : Value.t)] ;
  [%expect {| "(false :boom)" |}]

let%expect_test "a panic caught inside a closure" =
  Vm.with_
  @@ fun vm ->
  let env = Env.create ~vm in
  let array = Array.create ~vm () in
  Env.define env "catch-panic"
    (Closure.create ~vm (fun _ ->
         match Array.set array (-1) Nil with
         | () ->
             Keyword "no-panic"
         | exception Vm.Panic _ ->
             Keyword "caught" ) ) ;
  print_s [%sexp (Env.dostring_exn env "(catch-panic)" : Value.t)] ;
  [%expect {| :caught |}] ;
  (* ... also through a nested dostring *)
  Env.define env "nested"
    (Closure.create ~vm (fun _ ->
         Value.view (Env.dostring_exn env "(catch-panic)") ) ) ;
  print_s [%sexp (Env.dostring_exn env "(nested)" : Value.t)] ;
  [%expect {| :caught |}] ;
  (* ... and repeatedly, with both GCs running *)
  for _ = 1 to 500 do
    let (_ : Value.t) = Env.dostring_exn env "(catch-panic) (gccollect)" in
    Gc.full_major ()
  done

let%expect_test "arguments survive Janet's GC" =
  Vm.with_
  @@ fun vm ->
  let env = Env.create ~vm in
  let kept = ref [] in
  Env.define env "keep"
    (Closure.create ~vm (fun args ->
         kept := args ;
         Nil ) ) ;
  let (_ : Value.t) = Env.dostring_exn env "(keep @{:a 1}) (gccollect)" in
  print_s [%sexp (!kept : Value.t list)] ;
  [%expect {| ("@{:a 1}") |}]

let%expect_test "a closure is freed once Janet drops it" =
  Vm.with_
  @@ fun vm ->
  let env = Env.create ~vm in
  let () =
    let marker = ref () in
    Gc.Expert.add_finalizer_exn marker (fun _ -> print_endline "freed") ;
    ignore
      (Closure.create ~vm (fun _ -> Gc.keep_alive marker ; Nil) : Value.data)
  in
  Gc.full_major () ;
  [%expect {| |}] ;
  (* Janet held it until now *)
  let (_ : Value.t) = Env.dostring_exn env "(gccollect)" in
  Gc.full_major () ; [%expect {| freed |}]
