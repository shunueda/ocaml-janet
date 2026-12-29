/*
 * A Janet abstract type that holds an OCaml closure, for Janet -> OCaml
 * function calls
 */

#include "convert.h"
#include <caml/callback.h>
#include <caml/memory.h>

static int closure_gc(void *data, size_t len) {
  caml_remove_generational_global_root((value *)data);
  return 0;
}

static int closure_invoke(value *closure, int32_t argc, const Janet *argv,
                          Janet *out) {
  CAMLparam0();
  CAMLlocal2(args, arg);
  args = caml_alloc(argc, 0);
  for (int32_t i = 0; i < argc; i++) {
    arg = alloc_janet(argv[i]);
    Store_field(args, i, arg);
  }
  value res = caml_callback_exn(*closure, args);
  if (Is_exception_result(res)) {
    *out = janet_wrap_nil();
    CAMLreturnT(int, 0);
  }
  *out = Janet_val(Field(res, 0));
  CAMLreturnT(int, Tag_val(res) == 0);
}

static Janet closure_call(void *data, int32_t argc, Janet *argv) {
  Janet out;
  if (!closure_invoke((value *)data, argc, argv, &out)) {
    janet_panicv(out);
  }
  return out;
}

static const JanetAbstractType closure_type = {
    .name = "ocaml/closure",
    .gc = closure_gc,
    .call = closure_call,
};

CAMLprim value ocaml_janet_closure(value fn_value) {
  CAMLparam1(fn_value);
  value *data = janet_abstract(&closure_type, sizeof(value));
  *data = fn_value;
  // Prevent OCaml GC from freeing / moving out pointer
  caml_register_generational_global_root(data);
  CAMLreturn(alloc_janet(janet_wrap_abstract(data)));
}
