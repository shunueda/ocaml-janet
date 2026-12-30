(lang dune 3.24)

(name janet)

(license
 GPL-3.0-or-later
 ;; vendored Janet source
 MIT)

(authors "Shun Ueda <git@shunueda.org>")

(maintainers "Shun Ueda <git@shunueda.org>")

(source
 (github shunueda/ocaml-janet))

(package
 (name janet)
 (synopsis "OCaml bindings to the Janet programming language")
 (description
  "Bindings to the Janet programming language. Evaluate Janet code from OCaml, call functions in both directions, share data, and run fibers.")
 (tags
  (janet bindings))
 (depends
  (ocaml
   (>= 5.1))
  (base
   (>= v0.17))
  base-threads
  ppx_sexp_conv
  ppx_sexp_message
  ppx_sexp_value
  (core :with-test)
  (core_unix :with-test)
  (expect_test_helpers_core :with-test)
  (ppx_jane :with-test)
  (ppx_js_style :with-test)))

(package
 (name ppx_janet)
 (synopsis "WIP ppx for Janet")
 (description "WIP ppx for Janet")
 (tags
  (janet bindings))
 (depends
  (ocaml
   (>= 5.1))
  (base
   (>= v0.17))
  (janet
   (= :version))
  ppx_string
  (core :with-test)
  ppxlib
  (expect_test_helpers_core :with-test)
  (ppx_jane :with-test)
  (ppx_js_style :with-test)))

(package
 (name janet-demo)
 (depends
  (janet
   (= :version))
  (core
   (>= v0.17))))
