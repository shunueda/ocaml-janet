Evaluate Janet:

  $ echo '(+ 1 2)' | ocaml-janet-demo
  janet> 3
  janet> 

Call an OCaml function, passing values both ways:

  $ echo '(ocaml/upcase "hello")' | ocaml-janet-demo
  janet> "HELLO"
  janet> 

OCaml errors become Janet errors:

  $ echo '(ocaml/upcase 1)' | ocaml-janet-demo
  janet> error: expected a string
  janet> 

  $ echo '(try (ocaml/upcase 1) ([e] (string "caught: " e)))' | ocaml-janet-demo
  janet> "caught: expected a string"
  janet> 

Janet errors are reported:

  $ echo '(error "boom")' | ocaml-janet-demo
  janet> error: boom
  janet> 
