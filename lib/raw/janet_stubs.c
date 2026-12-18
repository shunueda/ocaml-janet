#include "../../vendor/janet.c"
#include <caml/alloc.h>
#include <caml/custom.h>
#include <caml/fail.h>
#include <caml/memory.h>
#include <caml/mlvalues.h>
#include <stdint.h>

#define JanetTable_val(v) (*((JanetTable **)Data_custom_val(v)))

static struct custom_operations janet_table_ops = {"janet_table",
                                                   custom_finalize_default,
                                                   custom_compare_default,
                                                   custom_hash_default,
                                                   custom_serialize_default,
                                                   custom_deserialize_default,
                                                   custom_compare_ext_default,
                                                   custom_fixed_length_default};

#define Janet_val(v) (*((Janet *)Data_custom_val(v)))

static struct custom_operations janet_custom_ops = {
    "janet",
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

CAMLprim value dostring(value env_value, value str_value, value source_value,
                        value out_value) {
  CAMLparam4(env_value, str_value, source_value, out_value);
  const char *str = String_val(str_value);
  const char *source_path = String_val(source_value);
  JanetTable *env = JanetTable_val(env_value);
  Janet out = Janet_val(out_value);
  int res = janet_dostring(env, str, source_path, &out);
  Janet_val(out_value) = out;
  CAMLreturn(Val_int(res));
}

CAMLprim value table(value capacity_value) {
  CAMLparam1(capacity_value);
  const int capacity = Int_val(capacity_value);
  JanetTable *env = janet_table(capacity);
  CAMLreturn(alloc_janet_table(env));
}

CAMLprim value janet(value unit) {
  CAMLparam1(unit);
  Janet j = janet_wrap_nil(); // I think it's ok to leave uninitialized?
  value v = caml_alloc_custom(&janet_custom_ops, sizeof(Janet), 0, 1);
  Janet_val(v) = j;
  CAMLreturn(v);
};

CAMLprim value type(value janet_value) {
  CAMLparam1(janet_value);
  Janet jnt = Janet_val(janet_value);
  CAMLreturn(Val_int(janet_type(jnt)));
}

CAMLprim value unwrap_double(value janet_value) {
  CAMLparam1(janet_value);
  Janet jnt = Janet_val(janet_value);
  double v = janet_unwrap_number(jnt);
  CAMLreturn(caml_copy_double(v));
}

CAMLprim value unwrap_boolean(value janet_value) {
  CAMLparam1(janet_value);
  Janet jnt = Janet_val(janet_value);
  CAMLreturn(Val_bool(janet_unwrap_boolean(jnt)));
}

// For immutable byte arrays possibly containing NUL bytes
static value copy_janet_bytes(const uint8_t *bytes) {
  int32_t len = janet_string_length(bytes);
  return caml_alloc_initialized_string(len, (const char *)bytes);
}

CAMLprim value wrap_string(value string_value) {
  CAMLparam1(string_value);
  const char *str = String_val(string_value);
  int32_t len = caml_string_length(string_value);
  JanetString jntstr = janet_string((const uint8_t *)str, len);
  Janet jnt = janet_wrap_string(jntstr);
  value v = caml_alloc_custom(&janet_custom_ops, sizeof(Janet), 0, 1);
  Janet_val(v) = jnt;
  CAMLreturn(v);
}

CAMLprim value unwrap_string(value janet_value) {
  CAMLparam1(janet_value);
  Janet jnt = Janet_val(janet_value);
  CAMLreturn(copy_janet_bytes(janet_unwrap_string(jnt)));
}

CAMLprim value unwrap_symbol(value janet_value) {
  CAMLparam1(janet_value);
  Janet jnt = Janet_val(janet_value);
  CAMLreturn(copy_janet_bytes(janet_unwrap_symbol(jnt)));
}

CAMLprim value unwrap_keyword(value janet_value) {
  CAMLparam1(janet_value);
  Janet jnt = Janet_val(janet_value);
  CAMLreturn(copy_janet_bytes(janet_unwrap_keyword(jnt)));
}

CAMLprim value unwrap_table(value janet_value) {
  CAMLparam1(janet_value);
  Janet jnt = Janet_val(janet_value);
  JanetTable *jt = janet_unwrap_table(jnt);
  CAMLreturn(alloc_janet_table(jt));
}

CAMLprim value table_get(value table_value, value key_value) {
  CAMLparam2(table_value, key_value);
  JanetTable *table = JanetTable_val(table_value);
  Janet key = Janet_val(key_value);
  Janet val = janet_table_get(table, key);
  value v = caml_alloc_custom(&janet_custom_ops, sizeof(Janet), 0, 1);
  Janet_val(v) = val;
  CAMLreturn(v);
}

// Shims

void shim_table_set_proto(value env_value, value core_value) {
  JanetTable *env = JanetTable_val(env_value);
  JanetTable *core = JanetTable_val(core_value);
  env->proto = core;
}
