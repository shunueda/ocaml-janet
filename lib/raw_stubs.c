#include "janet.h"
#include <caml/alloc.h>
#include <caml/custom.h>
#include <caml/fail.h>
#include <caml/memory.h>
#include <caml/mlvalues.h>
#include <stdint.h>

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

static value alloc_janet(Janet j) {
  value v = caml_alloc_custom(&janet_custom_ops, sizeof(Janet), 0, 1);
  Janet_val(v) = j;
  return v;
}

CAMLprim value ocaml_janet_init(value unit) { return Val_int(janet_init()); }

CAMLprim value ocaml_janet_deinit(value unit) {
  janet_deinit();
  return Val_unit;
}

CAMLprim value ocaml_janet_core_env(value unit) {
  CAMLparam1(unit);
  CAMLreturn(alloc_janet(janet_wrap_table(janet_core_env(NULL))));
}

CAMLprim value ocaml_janet_dostring(value env_value, value str_value,
                                    value source_value, value out_value) {
  CAMLparam4(env_value, str_value, source_value, out_value);
  const char *str = String_val(str_value);
  const char *source_path = String_val(source_value);
  JanetTable *env = janet_unwrap_table(Janet_val(env_value));
  Janet out = Janet_val(out_value);
  int res = janet_dostring(env, str, source_path, &out);
  Janet_val(out_value) = out;
  CAMLreturn(Val_int(res));
}

CAMLprim value ocaml_janet_type(value janet_value) {
  CAMLparam1(janet_value);
  CAMLreturn(Val_int(janet_type(Janet_val(janet_value))));
}

CAMLprim value ocaml_janet_wrap_nil(value unit) {
  CAMLparam1(unit);
  CAMLreturn(alloc_janet(janet_wrap_nil()));
}

CAMLprim value ocaml_janet_wrap_boolean(value bool_value) {
  CAMLparam1(bool_value);
  CAMLreturn(alloc_janet(janet_wrap_boolean(Bool_val(bool_value))));
}

CAMLprim value ocaml_janet_unwrap_boolean(value janet_value) {
  CAMLparam1(janet_value);
  CAMLreturn(Val_bool(janet_unwrap_boolean(Janet_val(janet_value))));
}

CAMLprim value ocaml_janet_wrap_number_safe(value number_value) {
  CAMLparam1(number_value);
  CAMLreturn(alloc_janet(janet_wrap_number_safe(Double_val(number_value))));
}

CAMLprim value ocaml_janet_unwrap_number(value janet_value) {
  CAMLparam1(janet_value);
  double d = janet_unwrap_number(Janet_val(janet_value));
  CAMLreturn(caml_copy_double(d));
}

// For immutable byte arrays possibly containing NUL bytes
static value copy_janet_bytes(const uint8_t *bytes) {
  int32_t len = janet_string_length(bytes);
  return caml_alloc_initialized_string(len, (const char *)bytes);
}

#define OCAML_BYTES(v) ((const uint8_t *)String_val(v))
#define OCAML_LENGTH(v) ((int32_t)caml_string_length(v))

CAMLprim value ocaml_janet_stringv(value string_value) {
  CAMLparam1(string_value);
  CAMLreturn(alloc_janet(
      janet_stringv(OCAML_BYTES(string_value), OCAML_LENGTH(string_value))));
}

CAMLprim value ocaml_janet_unwrap_string(value janet_value) {
  CAMLparam1(janet_value);
  CAMLreturn(copy_janet_bytes(janet_unwrap_string(Janet_val(janet_value))));
}

CAMLprim value ocaml_janet_symbolv(value string_value) {
  CAMLparam1(string_value);
  CAMLreturn(alloc_janet(
      janet_symbolv(OCAML_BYTES(string_value), OCAML_LENGTH(string_value))));
}

CAMLprim value ocaml_janet_unwrap_symbol(value janet_value) {
  CAMLparam1(janet_value);
  CAMLreturn(copy_janet_bytes(janet_unwrap_symbol(Janet_val(janet_value))));
}

CAMLprim value ocaml_janet_keywordv(value string_value) {
  CAMLparam1(string_value);
  CAMLreturn(alloc_janet(
      janet_keywordv(OCAML_BYTES(string_value), OCAML_LENGTH(string_value))));
}

CAMLprim value ocaml_janet_unwrap_keyword(value janet_value) {
  CAMLparam1(janet_value);
  CAMLreturn(copy_janet_bytes(janet_unwrap_keyword(Janet_val(janet_value))));
}

CAMLprim value ocaml_janet_table_get(value table_value, value key_value) {
  CAMLparam2(table_value, key_value);
  JanetTable *table = janet_unwrap_table(Janet_val(table_value));
  CAMLreturn(alloc_janet(janet_table_get(table, Janet_val(key_value))));
}

CAMLprim value ocaml_janet_pcall(value fun_value, value argn_value,
                                 value argv_value, value out_value,
                                 value fiber_arg) {
  CAMLparam5(fun_value, argn_value, argv_value, out_value, fiber_arg);
  JanetFunction *fun = janet_unwrap_function(Janet_val(fun_value));
  int32_t argn = Int_val(argn_value);

  Janet *argv = janet_malloc(sizeof(Janet) * argn);
  for (int32_t i = 0; i < argn; i++) {
    value field = Field(argv_value, i);
    argv[i] = Janet_val(field);
  }

  Janet out = Janet_val(out_value);

  // TODO support fiber arg
  // JanetFiber *fiber = janet_unwrap_fiber(Janet_val(fiber_arg));

  JanetFiber *fiber = NULL;

  int res = janet_pcall(fun, argn, argv, &out, &fiber);
  Janet_val(out_value) = out;
  CAMLreturn(Val_int(res));
}

CAMLprim value ocaml_janet_resolve(value env_value, value sym_value,
                                   value out_value) {
  CAMLparam3(env_value, sym_value, out_value);
  JanetTable *env = janet_unwrap_table(Janet_val(env_value));
  JanetSymbol sym = janet_unwrap_symbol(Janet_val(sym_value));
  Janet out = Janet_val(out_value);
  JanetBindingType type = janet_resolve(env, sym, &out);
  Janet_val(out_value) = out;
  CAMLreturn(Val_int(type));
}

CAMLprim value ocaml_janet_def(value env_value, value name_value,
                               value val_value, value doc_value) {
  CAMLparam4(env_value, name_value, val_value, doc_value);
  JanetTable *env = janet_unwrap_table(Janet_val(env_value));
  const char *doc = Is_some(doc_value) ? String_val(Some_val(doc_value)) : NULL;
  janet_def(env, String_val(name_value), Janet_val(val_value), doc);
  CAMLreturn(Val_unit);
}

CAMLprim value ocaml_janet_array_peek(value array_value) {
  CAMLparam1(array_value);
  JanetArray *array = janet_unwrap_array(Janet_val(array_value));
  CAMLreturn(alloc_janet(janet_array_peek(array)));
}

CAMLprim value ocaml_janet_array(value capacity_value) {
  CAMLparam1(capacity_value);
  CAMLreturn(
      alloc_janet(janet_wrap_array(janet_array(Int_val(capacity_value)))));
}

CAMLprim value ocaml_janet_array_push(value array_value, value x_value) {
  CAMLparam2(array_value, x_value);
  janet_array_push(janet_unwrap_array(Janet_val(array_value)),
                   Janet_val(x_value));
  CAMLreturn(Val_unit);
}

CAMLprim value ocaml_janet_putindex(value ds_value, value index_value,
                                    value x_value) {
  CAMLparam3(ds_value, index_value, x_value);
  janet_putindex(Janet_val(ds_value), Int_val(index_value), Janet_val(x_value));
  CAMLreturn(Val_unit);
}

CAMLprim value ocaml_janet_gcroot(value root_value) {
  CAMLparam1(root_value);
  janet_gcroot(Janet_val(root_value));
  CAMLreturn(Val_unit);
}

CAMLprim value ocaml_janet_table(value capacity_value) {
  CAMLparam1(capacity_value);
  CAMLreturn(
      alloc_janet(janet_wrap_table(janet_table(Int_val(capacity_value)))));
}

CAMLprim value ocaml_janet_table_put(value table_value, value key_value,
                                     value x_value) {
  CAMLparam3(table_value, key_value, x_value);
  janet_table_put(janet_unwrap_table(Janet_val(table_value)),
                  Janet_val(key_value), Janet_val(x_value));
  CAMLreturn(Val_unit);
}
