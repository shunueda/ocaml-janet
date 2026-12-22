Evaluate expressions and print results:

  $ printf '(+ 1 2)\n(def xs @[1 2 3])\n(map inc xs)\n' | ocaml-janet
  janet> 3
  janet> @[1 2 3]
  janet> @[2 3 4]
  janet> 

Call a function defined in OCaml:

  $ printf '(string? (ocaml/version))\n' | ocaml-janet
  janet> true
  janet> 

Errors are reported and the REPL keeps going:

  $ printf '(error "boom")\n(+ 1 1)\n' | ocaml-janet
  janet> error: boom
    in thunk [repl] on line 1, column 1
  janet> 2
  janet> 
