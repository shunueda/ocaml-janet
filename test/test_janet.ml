open! Core

let ( let@ ) f k = f k

let%expect_test "Basic eval" =
  let@ vm = Janet.Vm.with_ in
  let env = Janet.Env.create vm in
  let _ =
    Janet.Env.dostring env ~str:"(print `Hello, Janet!`)" ~source:"main"
  in
  [%expect {| Hello, Janet! |}]

let%expect_test "Envs are isolated" =
  let@ vm = Janet.Vm.with_ in
  let a = Janet.Env.create vm in
  let b = Janet.Env.create vm in
  let _ = Janet.Env.dostring a ~str:"(def x 1)" ~source:"a" in
  let _ =
    Janet.Env.dostring b
      ~str:"(print (if (get (curenv) 'x) `leaked` `isolated`))" ~source:"b"
  in
  [%expect {| isolated |}]

let%expect_test "Getting result back" =
  let@ vm = Janet.Vm.with_ in
  let env = Janet.Env.create vm in
  let value = Janet.Env.dostring_exn env ~str:"(+ 1 3)" ~source:"a" in
  begin match Janet.Value.view value with
  | Number n ->
      n |> Float.to_string |> print_endline
  | _ ->
      failwith "unexpected"
  end ;
  [%expect {| 4. |}]

let%expect_test "Error" =
  Printexc.record_backtrace false ;
  let@ vm = Janet.Vm.with_ in
  let env = Janet.Env.create vm in
  let value = Janet.Env.dostring env ~str:"(+ 1 " ~source:"a" in
  print_s [%sexp (value : (_, Janet.Env.error) Result.t)] ;
  [%expect
    {|
    (Error
     (Parse
      "a:1:5: parse error: unexpected end of source, ( opened at line 1, column 1"))
    |}]

let%expect_test "Non-string runtime error" =
  Printexc.record_backtrace false ;
  let@ vm = Janet.Vm.with_ in
  let env = Janet.Env.create vm in
  let value = Janet.Env.dostring env ~str:"(error 42)" ~source:"a" in
  print_s [%sexp (value : (_, Janet.Env.error) Result.t)] ;
  [%expect {| (Error (Runtime 42)) |}]

let%expect_test "table" =
  let@ vm = Janet.Vm.with_ in
  let env = Janet.Env.create vm in
  let value = Janet.Env.dostring_exn env ~str:"@{`a` `b`}" ~source:"a" in
  begin match Janet.Value.view value with
  | Table j ->
      let v = Janet.Table.get j (String "a") in
      begin match Janet.Value.view v with
      | String s ->
          print_endline s
      | _ ->
          failwith "unexpected"
      end
  | _ ->
      failwith "unexpected"
  end ;
  [%expect {| b |}]

let%expect_test "call function from ocaml" =
  let@ vm = Janet.Vm.with_ in
  let env = Janet.Env.create vm in
  let value =
    Janet.Env.dostring_exn env ~str:"(defn add [a b] (+ a b))" ~source:"a"
  in
  begin match Janet.Value.view value with
  | Function f ->
      let v = Janet.Function.pcall_exn f [Number 1.; Number 2.] in
      begin match Janet.Value.view v with
      | Number n ->
          n |> Float.to_string |> print_endline
      | _ ->
          failwith "unexpected"
      end
  | _ ->
      failwith "unexpected"
  end ;
  [%expect {| 3. |}]

let%expect_test "lookup" =
  let@ vm = Janet.Vm.with_ in
  let env = Janet.Env.create vm in
  let _ = Janet.Env.dostring_exn env ~str:"(def x 42)" ~source:"a" in
  begin match Janet.Env.lookup env "x" with
  | Some v -> (
    match Janet.Value.view v with
    | Number n ->
        n |> Float.to_string |> print_endline
    | _ ->
        failwith "unexpected" )
  | None ->
      failwith "unexpected"
  end ;
  [%expect {| 42. |}]

let%expect_test "define" =
  let@ vm = Janet.Vm.with_ in
  let env = Janet.Env.create vm in
  Janet.Env.define env "greeting" (String "hello") ;
  let _ = Janet.Env.dostring_exn env ~str:"(print greeting)" ~source:"a" in
  [%expect {| hello |}]

let%expect_test "value held by ocaml survives janet gc" =
  let@ vm = Janet.Vm.with_ in
  let env = Janet.Env.create vm in
  let _ =
    Janet.Env.dostring_exn env ~str:"(def weak (array/weak 1))" ~source:"a"
  in
  let held =
    Janet.Env.dostring_exn env ~str:"(let [t @{:a 1}] (array/push weak t) t)"
      ~source:"a"
  in
  let _ =
    Janet.Env.dostring_exn env ~str:"(gccollect) (pp (get weak 0))" ~source:"a"
  in
  ignore (held : Janet.Value.t) ;
  [%expect {| @{:a 1} |}]

let%expect_test "value dropped by ocaml is collected by janet" =
  let@ vm = Janet.Vm.with_ in
  let env = Janet.Env.create vm in
  let _ =
    Janet.Env.dostring_exn env ~str:"(def weak (array/weak 1))" ~source:"a"
  in
  let () =
    let held =
      Janet.Env.dostring_exn env ~str:"(let [t @{:a 1}] (array/push weak t) t)"
        ~source:"a"
    in
    ignore (held : Janet.Value.t)
  in
  Gc.full_major () ;
  let _ =
    Janet.Env.dostring_exn env ~str:"(gccollect) (pp (get weak 0))" ~source:"a"
  in
  [%expect {| nil |}]

let%expect_test "value used after vm is gone raises" =
  let v =
    let@ vm = Janet.Vm.with_ in
    let env = Janet.Env.create vm in
    Janet.Env.dostring_exn env ~str:"@{}" ~source:"a"
  in
  begin match Janet.Value.view v with
  | _ ->
      print_endline "no error"
  | exception Invalid_argument msg ->
      print_endline msg
  end ;
  [%expect {| stale Janet value |}]

let%expect_test "call ocaml from janet" =
  let@ vm = Janet.Vm.with_ in
  let env = Janet.Env.create vm in
  let add =
    Janet.Closure.create vm (fun args ->
        match List.map args ~f:Janet.Value.view with
        | [Number a; Number b] ->
            Number (a +. b)
        | _ ->
            failwith "expected two numbers" )
  in
  Janet.Env.define env "add" add ;
  let _ =
    Janet.Env.dostring_exn env ~str:"(gccollect) (print (add 1 2))" ~source:"a"
  in
  [%expect {| 3 |}]

let%expect_test "ocaml exception becomes janet error" =
  let@ vm = Janet.Vm.with_ in
  let env = Janet.Env.create vm in
  Janet.Env.define env "boom"
    (Janet.Closure.create vm (fun _ -> failwith "boom")) ;
  let _ =
    Janet.Env.dostring_exn env
      ~str:"(print (match (protect (boom)) [true _] `ok` [false e] e))"
      ~source:"a"
  in
  [%expect {| (Failure boom) |}]

let%expect_test "callback can keep its arguments" =
  let@ vm = Janet.Vm.with_ in
  let env = Janet.Env.create vm in
  let kept = ref None in
  Janet.Env.define env "keep"
    (Janet.Closure.create vm (fun args ->
         kept := List.hd args ;
         Nil ) ) ;
  let _ =
    Janet.Env.dostring_exn env ~str:"(keep @{:a `kept`}) (gccollect)"
      ~source:"a"
  in
  begin match Option.map !kept ~f:Janet.Value.view with
  | Some (Table t) -> (
    match Janet.Table.get t (Keyword "a") |> Janet.Value.view with
    | String s ->
        print_endline s
    | _ ->
        failwith "unexpected" )
  | _ ->
      failwith "unexpected"
  end ;
  [%expect {| kept |}]

let%expect_test "closure dropped by janet is released" =
  let@ vm = Janet.Vm.with_ in
  let env = Janet.Env.create vm in
  let () =
    let marker = ref () in
    Gc.Expert.add_finalizer_exn marker (fun _ -> print_endline "released") ;
    ignore
      ( Janet.Closure.create vm (fun _ ->
            ignore (marker : unit ref) ;
            Nil )
        : Janet.Value.data )
  in
  Gc.full_major () ;
  let _ = Janet.Env.dostring_exn env ~str:"(gccollect)" ~source:"a" in
  Gc.full_major () ; [%expect {| released |}]

let%expect_test "table built from ocaml" =
  let@ vm = Janet.Vm.with_ in
  let t = Janet.Table.of_alist vm [(Keyword "a", Number 1.)] in
  Janet.Table.put t (Keyword "b") (Number 2.) ;
  print_s [%sexp (Janet.Table.get t (Keyword "b") : Janet.Value.t)] ;
  [%expect {| 2 |}]

let%expect_test "struct built from ocaml" =
  let@ vm = Janet.Vm.with_ in
  let st = Janet.Struct.of_alist vm [(Keyword "a", Number 1.)] in
  print_s [%sexp (Janet.Struct.get st (Keyword "a") : Janet.Value.t)] ;
  [%expect {| 1 |}]

let%expect_test "array built from ocaml" =
  let@ vm = Janet.Vm.with_ in
  let a = Janet.Array.create vm in
  Janet.Array.push a (Number 1.) ;
  print_s [%sexp (Janet.Array.get a 0 : Janet.Value.t)] ;
  [%expect {| 1 |}]

let%expect_test "tuple from janet" =
  let@ vm = Janet.Vm.with_ in
  let env = Janet.Env.create vm in
  begin match
    Janet.Env.dostring_exn env ~str:"[1 2]" ~source:"a" |> Janet.Value.view
  with
  | Tuple t ->
      print_s [%sexp (Janet.Tuple.get t 1 : Janet.Value.t)]
  | _ ->
      failwith "unexpected"
  end ;
  [%expect {| 2 |}]

let%expect_test "buffer built from ocaml" =
  let@ vm = Janet.Vm.with_ in
  let env = Janet.Env.create vm in
  Janet.Env.define env "b" (Buffer (Janet.Buffer.of_string vm "hello")) ;
  let _ = Janet.Env.dostring_exn env ~str:"(pp b)" ~source:"a" in
  [%expect {| @"hello" |}]

let%expect_test "pcall_exn raises on error" =
  let@ vm = Janet.Vm.with_ in
  let env = Janet.Env.create vm in
  let value =
    Janet.Env.dostring_exn env ~str:"(fn [] (error 42))" ~source:"a"
  in
  begin match Janet.Value.view value with
  | Function f -> (
    match Janet.Function.pcall_exn f [] with
    | _ ->
        print_endline "no error"
    | exception exn ->
        print_s [%sexp (exn : exn)] )
  | _ ->
      failwith "unexpected"
  end ;
  [%expect {| 42 |}]

let%expect_test "array of_list and to_list" =
  let@ vm = Janet.Vm.with_ in
  let a = Janet.Array.of_list vm [Number 1.; Number 2.] in
  print_s [%sexp (Janet.Array.to_list a : Janet.Value.t list)] ;
  [%expect {| (1 2) |}]

let%expect_test "tuple of_list and to_list" =
  let@ vm = Janet.Vm.with_ in
  let t = Janet.Tuple.of_list vm [Number 1.; Number 2.] in
  print_s [%sexp (Janet.Tuple.to_list t : Janet.Value.t list)] ;
  [%expect {| (1 2) |}]

let%expect_test "buffer to_string" =
  let@ vm = Janet.Vm.with_ in
  print_endline (Janet.Buffer.to_string (Janet.Buffer.of_string vm "hello")) ;
  [%expect {| hello |}]

let%expect_test "array set" =
  let@ vm = Janet.Vm.with_ in
  let a = Janet.Array.of_list vm [Number 1.] in
  Janet.Array.set a 2 (Number 3.) ;
  print_s [%sexp (Janet.Array.to_list a : Janet.Value.t list)] ;
  begin match Janet.Array.set a (-1) Nil with
  | () ->
      print_endline "no error"
  | exception exn ->
      print_s [%sexp (exn : exn)]
  end ;
  [%expect
    {|
    (1 nil 3)
    ("Janet__Vm.Panic(\"expected integer key for array in range [0, 2147483646), got -1\")")
    |}]

let%expect_test "array set error inside a callback" =
  let@ vm = Janet.Vm.with_ in
  let env = Janet.Env.create vm in
  let a = Janet.Array.create vm in
  Janet.Env.define env "bad-set"
    (Janet.Closure.create vm (fun _ ->
         match Janet.Array.set a (-1) Nil with
         | () ->
             String "no error"
         | exception _ ->
             String "caught" ) ) ;
  let _ = Janet.Env.dostring_exn env ~str:"(print (bad-set))" ~source:"a" in
  [%expect {| caught |}]

let%expect_test "janet continues after a panic caught in a callback" =
  let@ vm = Janet.Vm.with_ in
  let env = Janet.Env.create vm in
  let a = Janet.Array.create vm in
  Janet.Env.define env "bad-set"
    (Janet.Closure.create vm (fun _ ->
         match Janet.Array.set a (-1) Nil with
         | () ->
             String "no error"
         | exception _ ->
             String "caught" ) ) ;
  let _ =
    Janet.Env.dostring_exn env
      ~str:
        "(defn h [] :tail-call-result) (defn g [] (bad-set) (h)) (pp (g)) (pp \
         (+ 1 (length (bad-set))))"
      ~source:"a"
  in
  [%expect {|
    :tail-call-result
    7
    |}]

let%expect_test "janet error handling inside a callback is unaffected" =
  let@ vm = Janet.Vm.with_ in
  let env = Janet.Env.create vm in
  Janet.Env.define env "inner"
    (Janet.Closure.create vm (fun _ ->
         match
           Janet.Env.dostring env ~str:"(error :inner-failure)" ~source:"b"
         with
         | Ok _ ->
             String "no error"
         | Error e ->
             String (Sexp.to_string [%sexp (e : Janet.Env.error)]) ) ) ;
  let _ =
    Janet.Env.dostring_exn env ~str:"(pp (protect (error :outer))) (pp (inner))"
      ~source:"a"
  in
  [%expect
    {|
    (false :outer)
    error: inner-failure
      in thunk [b] on line 1, column 1
    "(Runtime inner-failure)"
    |}]

let%expect_test "panic in a nested callback" =
  let@ vm = Janet.Vm.with_ in
  let env = Janet.Env.create vm in
  let a = Janet.Array.create vm in
  Janet.Env.define env "bad-set"
    (Janet.Closure.create vm (fun _ ->
         match Janet.Array.set a (-1) Nil with
         | () ->
             String "no error"
         | exception _ ->
             String "caught" ) ) ;
  Janet.Env.define env "outer"
    (Janet.Closure.create vm (fun _ ->
         match Janet.Env.dostring env ~str:"(bad-set)" ~source:"b" with
         | Ok v ->
             String (Janet.Value.to_string v)
         | Error _ ->
             String "error" ) ) ;
  let _ = Janet.Env.dostring_exn env ~str:"(print (outer))" ~source:"a" in
  [%expect {| caught |}]

let%expect_test "many panics with gc on both sides" =
  let@ vm = Janet.Vm.with_ in
  let env = Janet.Env.create vm in
  let a = Janet.Array.create vm in
  let errors = ref 0 in
  Janet.Env.define env "bad-set"
    (Janet.Closure.create vm (fun _ ->
         ( match Janet.Array.set a (-1) Nil with
         | () ->
             ()
         | exception _ ->
             incr errors ) ;
         Nil ) ) ;
  for _ = 1 to 2000 do
    ( match Janet.Array.set a (-1) Nil with
    | () ->
        ()
    | exception _ ->
        incr errors ) ;
    let _ =
      Janet.Env.dostring_exn env ~str:"(bad-set) (gccollect)" ~source:"a"
    in
    Gc.full_major ()
  done ;
  print_s [%sexp (!errors : int)] ;
  [%expect {| 4000 |}]

let%expect_test "callback raises a janet error value" =
  let@ vm = Janet.Vm.with_ in
  let env = Janet.Env.create vm in
  Janet.Env.define env "bad"
    (Janet.Closure.create vm (fun _ ->
         raise (Janet.Closure.Error (Keyword "bad-arg")) ) ) ;
  let _ = Janet.Env.dostring_exn env ~str:"(pp (protect (bad)))" ~source:"a" in
  [%expect {| (false :bad-arg) |}]
