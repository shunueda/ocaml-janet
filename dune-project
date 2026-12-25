(lang dune 3.24)

(name janet)

(license GPL-3.0-or-later)

(package
 (name janet)
 (depends
  (ocaml
   (>= 5.1))
  (dune
   (>= 3.24))
  (core
   (>= v0.17))
  (core_unix
   (>= v0.17))
  (ppx_jane
   (>= v0.17))
  (expect_test_helpers_core :with-test)
  (ppx_expect :with-test)
  (ppx_inline_test :with-test)))
