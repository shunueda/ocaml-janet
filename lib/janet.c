#include "../vendor/janet.c"
#include <caml/alloc.h>
#include <caml/custom.h>
#include <caml/fail.h>
#include <caml/memory.h>
#include <caml/mlvalues.h>

void init(value unit) { janet_init(); };

void env(value unit) {}

void dostring(value str_value, value source_value) {
  JanetTable *env = janet_core_env(NULL);
  const char *str = String_val(str_value);
  const char *source_path = String_val(source_value);
  janet_dostring(env, str, source_path, NULL);
}
