#include "../../vendor/janet.c"
#include <caml/alloc.h>
#include <caml/custom.h>
#include <caml/fail.h>
#include <caml/memory.h>
#include <caml/mlvalues.h>

#define JanetTable_val(v) (*((JanetTable **)Data_custom_val(v)))

static struct custom_operations janet_table_ops = {"janet_table",
                                                   custom_finalize_default,
                                                   custom_compare_default,
                                                   custom_hash_default,
                                                   custom_serialize_default,
                                                   custom_deserialize_default,
                                                   custom_compare_ext_default,
                                                   custom_fixed_length_default};

static value alloc_janet_table(JanetTable *jt) {
  value v = caml_alloc_custom(&janet_table_ops, sizeof(JanetTable *), 0, 1);
  JanetTable_val(v) = jt;
  return v;
}

int init(value unit) { return janet_init(); };

void deinit(value unit) { return janet_deinit(); };

CAMLprim value core_env(value unit) {
  CAMLparam1(unit);
  JanetTable *env = janet_core_env(NULL);
  CAMLreturn(alloc_janet_table(env));
}

CAMLprim value dostring(value env_value, value str_value, value source_value) {
  CAMLparam3(env_value, str_value, source_value);
  const char *str = String_val(str_value);
  const char *source_path = String_val(source_value);
  JanetTable *env = JanetTable_val(env_value);
  CAMLreturn(janet_dostring(env, str, source_path, NULL));
}

CAMLprim value table(value capacity_value) {
  CAMLparam1(capacity_value);
  const int capacity = Int_val(capacity_value);
  JanetTable *env = janet_table(capacity);
  CAMLreturn(alloc_janet_table(env));
}

// Shims

void shim_table_set_proto(value env_value, value core_value) {
  JanetTable *env = JanetTable_val(env_value);
  JanetTable *core = JanetTable_val(core_value);
  env->proto = core;
};
