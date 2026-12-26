Evaluate Janet:

  $ echo '(+ 1 2)' | ocaml-janet-demo
  janet> 3
  janet> 

Call an OCaml function, passing values both ways:

  $ echo '(ocaml/add 1 2)' | ocaml-janet-demo
  janet> 3
  janet> 

OCaml errors become Janet errors:

  $ echo '(ocaml/add 1 :x)' | ocaml-janet-demo
  janet> error: bad-args
  janet> 

  $ echo '(try (ocaml/add 1 :x) ([e] [:caught e]))' | ocaml-janet-demo
  janet> (:caught :bad-args)
  janet> 

Janet errors are reported:

  $ echo '(error "boom")' | ocaml-janet-demo
  janet> error: boom
  janet> 
