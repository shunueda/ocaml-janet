#include <caml/alloc.h>
#include <caml/fail.h>
#include <caml/misc.h>
#include <caml/mlvalues.h>
#include <caml/osdeps.h>

CAMLprim value init(value unit) {
  CAMLparam1(unit);
  const char *str = "Janet";
  value n = caml_copy_string(str);
  CAMLreturn(n);
};
