(lang dune 3.24)

(name janet)

(generate_opam_files true)

(opam_file_location inside_opam_directory)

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
 (synopsis "Inline Janet code and derived conversions for OCaml")
 (description
  "PPX for the OCaml bindings to the Janet programming language. Write Janet code inline with its syntax checked at compile time, and derive conversions between OCaml types and Janet values.")
 (tags
  (janet ppx))
 (depends
  (ocaml
   (>= 5.1))
  (base
   (>= v0.17))
  (janet
   (= :version))
  ppx_sexp_conv
  ppx_sexp_message
  (ppx_string
   (and
    (>= v0.17)
    (< v0.18)))
  ppxlib
  (core :with-test)
  (expect_test_helpers_core :with-test)
  (ppx_jane :with-test)
  (ppx_js_style :with-test)))
