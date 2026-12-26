(lang dune 3.24)

(name janet)

(license GPL-3.0-or-later)

(authors "Shun Ueda <git@shunueda.org>")

(maintainers "Shun Ueda <git@shunueda.org>")

(source
 (github shunueda/ocaml-janet))

(package
 (name janet)
 (synopsis "OCaml bindings to the Janet programming language")
 (depends
  (ocaml
   (>= 5.1))
  (dune
   (>= 3.24))
  (base
   (>= v0.17))
  base-threads
  (ppx_sexp_conv
   (>= v0.17))
  (ppx_sexp_message
   (>= v0.17))
  (ppx_sexp_value
   (>= v0.17))
  (core :with-test)
  (core_unix :with-test)
  (expect_test_helpers_core :with-test)
  (ppx_assert :with-test)
  (ppx_compare :with-test)
  (ppx_expect :with-test)
  (ppx_inline_test :with-test)
  (ppx_js_style :with-test)))

(package
 (name janet-demo)
 (depends
  (janet
   (= :version))
  (core
   (>= v0.17))))
