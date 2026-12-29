/*
 * Thin bindings to the Janet C API.
 *
 * NB: These should have absolutely no opinion and should stick to just unboxing
 * argument, make one janet call, and box the result. Everything else belong in
 * OCaml layer. Long-term goal is to codegen this.
 */

#include "convert.h"
#include "protect.h"
#include <caml/memory.h>

CAMLprim value ocaml_janet_init(value unit) { return Val_int(janet_init()); }

CAMLprim value ocaml_janet_deinit(value unit) {
  janet_deinit();
  return Val_unit;
}

CAMLprim value ocaml_janet_vm_alloc(value unit) {
  return alloc_janet_vm(janet_vm_alloc());
}

CAMLprim value ocaml_janet_vm_free(value vm_value) {
  janet_vm_free(JanetVM_val(vm_value));
  return Val_unit;
}

CAMLprim value ocaml_janet_vm_save(value into_value) {
  janet_vm_save(JanetVM_val(into_value));
  return Val_unit;
}

CAMLprim value ocaml_janet_vm_load(value from_value) {
  janet_vm_load(JanetVM_val(from_value));
  return Val_unit;
}

CAMLprim value ocaml_janet_core_env(value replacements_value) {
  CAMLparam1(replacements_value);
  JanetTable *replacements =
      Is_some(replacements_value)
          ? janet_unwrap_table(Janet_val(Some_val(replacements_value)))
          : NULL;
  CAMLreturn(alloc_janet(
      janet_wrap_table(JANET_TRY(JanetTable *, janet_core_env(replacements)))));
}

CAMLprim value ocaml_janet_dostring(value env_value, value str_value,
                                    value source_value, value out_value) {
  CAMLparam4(env_value, str_value, source_value, out_value);
  char *str = copy_ocaml_string(str_value);
  char *source_path = copy_ocaml_string_option(source_value);
  JanetTable *env = janet_unwrap_table(Janet_val(env_value));
  Janet out = Janet_val(out_value);
  int res;
  JanetTryState state;
  JanetSignal signal =
      CATCH(&state, res = janet_dostring(env, str, source_path, &out));
  janet_free(str);
  janet_free(source_path);
  raise_if_panicked(&state, signal);
  Janet_val(out_value) = out;
  CAMLreturn(Val_int(res));
}

CAMLprim value ocaml_janet_dobytes(value env_value, value bytes_value,
                                   value len_value, value source_value,
                                   value out_value) {
  CAMLparam5(env_value, bytes_value, len_value, source_value, out_value);
  int32_t len = Int_val(len_value);
  uint8_t *bytes = janet_malloc(len);
  memcpy(bytes, OCAML_BYTES(bytes_value), len);
  char *source_path = copy_ocaml_string_option(source_value);
  JanetTable *env = janet_unwrap_table(Janet_val(env_value));
  Janet out = Janet_val(out_value);
  int res;
  JanetTryState state;
  JanetSignal signal =
      CATCH(&state, res = janet_dobytes(env, bytes, len, source_path, &out));
  janet_free(bytes);
  janet_free(source_path);
  raise_if_panicked(&state, signal);
  Janet_val(out_value) = out;
  CAMLreturn(Val_int(res));
}

CAMLprim value ocaml_janet_type(value janet_value) {
  CAMLparam1(janet_value);
  CAMLreturn(Val_int(JANET_TRY(JanetType, janet_type(Janet_val(janet_value)))));
}

CAMLprim value ocaml_janet_wrap_nil(value unit) {
  CAMLparam1(unit);
  CAMLreturn(alloc_janet(JANET_TRY(Janet, janet_wrap_nil())));
}

CAMLprim value ocaml_janet_wrap_boolean(value bool_value) {
  CAMLparam1(bool_value);
  CAMLreturn(
      alloc_janet(JANET_TRY(Janet, janet_wrap_boolean(Bool_val(bool_value)))));
}

CAMLprim value ocaml_janet_unwrap_boolean(value janet_value) {
  CAMLparam1(janet_value);
  CAMLreturn(
      Val_bool(JANET_TRY(int, janet_unwrap_boolean(Janet_val(janet_value)))));
}

CAMLprim value ocaml_janet_wrap_number_safe(value number_value) {
  CAMLparam1(number_value);
  CAMLreturn(alloc_janet(
      JANET_TRY(Janet, janet_wrap_number_safe(Double_val(number_value)))));
}

CAMLprim value ocaml_janet_unwrap_number(value janet_value) {
  CAMLparam1(janet_value);
  CAMLreturn(caml_copy_double(
      JANET_TRY(double, janet_unwrap_number(Janet_val(janet_value)))));
}

CAMLprim value ocaml_janet_stringv(value str_value, value len_value) {
  CAMLparam2(str_value, len_value);
  CAMLreturn(alloc_janet(JANET_TRY(
      Janet, janet_stringv(OCAML_BYTES(str_value), Int_val(len_value)))));
}

CAMLprim value ocaml_janet_unwrap_string(value janet_value) {
  CAMLparam1(janet_value);
  CAMLreturn(copy_janet_bytes(
      JANET_TRY(JanetString, janet_unwrap_string(Janet_val(janet_value)))));
}

CAMLprim value ocaml_janet_symbolv(value str_value, value len_value) {
  CAMLparam2(str_value, len_value);
  CAMLreturn(alloc_janet(JANET_TRY(
      Janet, janet_symbolv(OCAML_BYTES(str_value), Int_val(len_value)))));
}

CAMLprim value ocaml_janet_unwrap_symbol(value janet_value) {
  CAMLparam1(janet_value);
  CAMLreturn(copy_janet_bytes(
      JANET_TRY(JanetSymbol, janet_unwrap_symbol(Janet_val(janet_value)))));
}

CAMLprim value ocaml_janet_keywordv(value str_value, value len_value) {
  CAMLparam2(str_value, len_value);
  CAMLreturn(alloc_janet(JANET_TRY(
      Janet, janet_keywordv(OCAML_BYTES(str_value), Int_val(len_value)))));
}

CAMLprim value ocaml_janet_unwrap_keyword(value janet_value) {
  CAMLparam1(janet_value);
  CAMLreturn(copy_janet_bytes(
      JANET_TRY(JanetKeyword, janet_unwrap_keyword(Janet_val(janet_value)))));
}

CAMLprim value ocaml_janet_table_get(value table_value, value key_value) {
  CAMLparam2(table_value, key_value);
  CAMLreturn(alloc_janet(JANET_TRY(
      Janet, janet_table_get(janet_unwrap_table(Janet_val(table_value)),
                             Janet_val(key_value)))));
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

  int res;
  JanetTryState state;
  JanetSignal signal =
      CATCH(&state, res = janet_pcall(fun, argn, argv, &out, &fiber));
  janet_free(argv);
  raise_if_panicked(&state, signal);
  Janet_val(out_value) = out;
  CAMLreturn(Val_int(res));
}

CAMLprim value ocaml_janet_fiber(value callee_value, value capacity_value,
                                 value argc_value, value argv_value) {
  CAMLparam4(callee_value, capacity_value, argc_value, argv_value);
  int32_t argc = Int_val(argc_value);
  Janet *argv = janet_malloc(sizeof(Janet) * argc);
  for (int32_t i = 0; i < argc; i++) {
    argv[i] = Janet_val(Field(argv_value, i));
  }
  JanetFiber *fiber;
  JanetTryState state;
  JanetSignal signal =
      CATCH(&state,
            fiber = janet_fiber(janet_unwrap_function(Janet_val(callee_value)),
                                Int_val(capacity_value), argc, argv));
  janet_free(argv);
  raise_if_panicked(&state, signal);
  CAMLreturn(alloc_janet_fiber_option(fiber));
}

CAMLprim value ocaml_janet_continue(value fiber_value, value in_value,
                                    value out_value) {
  CAMLparam3(fiber_value, in_value, out_value);
  JanetFiber *fiber = janet_unwrap_fiber(Janet_val(fiber_value));
  Janet out = Janet_val(out_value);
  int res = JANET_TRY(int, janet_continue(fiber, Janet_val(in_value), &out));
  Janet_val(out_value) = out;
  CAMLreturn(Val_int(res));
}

CAMLprim value ocaml_janet_schedule(value fiber_value, value x_value) {
  CAMLparam2(fiber_value, x_value);
  PROTECT(janet_schedule(janet_unwrap_fiber(Janet_val(fiber_value)),
                         Janet_val(x_value)));
  CAMLreturn(Val_unit);
}

CAMLprim value ocaml_janet_loop_fiber(value fiber_value) {
  CAMLparam1(fiber_value);
  CAMLreturn(Val_int(JANET_TRY(
      int, janet_loop_fiber(janet_unwrap_fiber(Janet_val(fiber_value))))));
}

CAMLprim value ocaml_janet_current_fiber(value unit) {
  CAMLparam1(unit);
  CAMLreturn(alloc_janet_fiber_option(janet_current_fiber()));
}

CAMLprim value ocaml_janet_resolve(value env_value, value sym_value,
                                   value out_value) {
  CAMLparam3(env_value, sym_value, out_value);
  JanetTable *env = janet_unwrap_table(Janet_val(env_value));
  JanetSymbol sym = janet_unwrap_symbol(Janet_val(sym_value));
  Janet out = Janet_val(out_value);
  JanetBindingType type =
      JANET_TRY(JanetBindingType, janet_resolve(env, sym, &out));
  Janet_val(out_value) = out;
  CAMLreturn(Val_int(type));
}

CAMLprim value ocaml_janet_def(value env_value, value name_value,
                               value val_value, value doc_value) {
  CAMLparam4(env_value, name_value, val_value, doc_value);
  JanetTable *env = janet_unwrap_table(Janet_val(env_value));
  const char *doc = Is_some(doc_value) ? String_val(Some_val(doc_value)) : NULL;
  PROTECT(janet_def(env, String_val(name_value), Janet_val(val_value), doc));
  CAMLreturn(Val_unit);
}

CAMLprim value ocaml_janet_array_peek(value array_value) {
  CAMLparam1(array_value);
  CAMLreturn(alloc_janet(JANET_TRY(
      Janet, janet_array_peek(janet_unwrap_array(Janet_val(array_value))))));
}

CAMLprim value ocaml_janet_array(value capacity_value) {
  CAMLparam1(capacity_value);
  CAMLreturn(alloc_janet(janet_wrap_array(
      JANET_TRY(JanetArray *, janet_array(Int_val(capacity_value))))));
}

CAMLprim value ocaml_janet_array_push(value array_value, value x_value) {
  CAMLparam2(array_value, x_value);
  PROTECT(janet_array_push(janet_unwrap_array(Janet_val(array_value)),
                           Janet_val(x_value)));
  CAMLreturn(Val_unit);
}

CAMLprim value ocaml_janet_array_pop(value array_value) {
  CAMLparam1(array_value);
  CAMLreturn(alloc_janet(JANET_TRY(
      Janet, janet_array_pop(janet_unwrap_array(Janet_val(array_value))))));
}

CAMLprim value ocaml_janet_putindex(value ds_value, value index_value,
                                    value x_value) {
  CAMLparam3(ds_value, index_value, x_value);
  PROTECT(janet_putindex(Janet_val(ds_value), Int_val(index_value),
                         Janet_val(x_value)));
  CAMLreturn(Val_unit);
}

CAMLprim value ocaml_janet_put(value ds_value, value key_value, value x_value) {
  CAMLparam3(ds_value, key_value, x_value);
  PROTECT(
      janet_put(Janet_val(ds_value), Janet_val(key_value), Janet_val(x_value)));
  CAMLreturn(Val_unit);
}

CAMLprim value ocaml_janet_gcroot(value root_value) {
  CAMLparam1(root_value);
  PROTECT(janet_gcroot(Janet_val(root_value)));
  CAMLreturn(Val_unit);
}

CAMLprim value ocaml_janet_table(value capacity_value) {
  CAMLparam1(capacity_value);
  CAMLreturn(alloc_janet(janet_wrap_table(
      JANET_TRY(JanetTable *, janet_table(Int_val(capacity_value))))));
}

CAMLprim value ocaml_janet_table_put(value table_value, value key_value,
                                     value x_value) {
  CAMLparam3(table_value, key_value, x_value);
  PROTECT(janet_table_put(janet_unwrap_table(Janet_val(table_value)),
                          Janet_val(key_value), Janet_val(x_value)));
  CAMLreturn(Val_unit);
}

CAMLprim value ocaml_janet_table_remove(value table_value, value key_value) {
  CAMLparam2(table_value, key_value);
  CAMLreturn(alloc_janet(JANET_TRY(
      Janet, janet_table_remove(janet_unwrap_table(Janet_val(table_value)),
                                Janet_val(key_value)))));
}

// FIXME: Not a Janet C API call, accesses the struct field directly
CAMLprim value ocaml_janet_table_proto(value table_value) {
  CAMLparam1(table_value);
  CAMLlocal1(proto_value);
  JanetTable *proto = janet_unwrap_table(Janet_val(table_value))->proto;
  if (proto == NULL) {
    CAMLreturn(Val_none);
  }
  proto_value = alloc_janet(janet_wrap_table(proto));
  CAMLreturn(caml_alloc_some(proto_value));
}

// FIXME: Not a Janet C API call, accesses the struct field directly
CAMLprim value ocaml_janet_table_set_proto(value table_value,
                                           value proto_value) {
  CAMLparam2(table_value, proto_value);
  janet_unwrap_table(Janet_val(table_value))->proto =
      Is_some(proto_value)
          ? janet_unwrap_table(Janet_val(Some_val(proto_value)))
          : NULL;
  CAMLreturn(Val_unit);
}

CAMLprim value ocaml_janet_equals(value x_value, value y_value) {
  CAMLparam2(x_value, y_value);
  CAMLreturn(Val_bool(
      JANET_TRY(int, janet_equals(Janet_val(x_value), Janet_val(y_value)))));
}

CAMLprim value ocaml_janet_hash(value x_value) {
  CAMLparam1(x_value);
  CAMLreturn(Val_int(JANET_TRY(int32_t, janet_hash(Janet_val(x_value)))));
}

CAMLprim value ocaml_janet_compare(value x_value, value y_value) {
  CAMLparam2(x_value, y_value);
  CAMLreturn(Val_int(
      JANET_TRY(int, janet_compare(Janet_val(x_value), Janet_val(y_value)))));
}

CAMLprim value ocaml_janet_next(value ds_value, value key_value) {
  CAMLparam2(ds_value, key_value);
  CAMLreturn(alloc_janet(
      JANET_TRY(Janet, janet_next(Janet_val(ds_value), Janet_val(key_value)))));
}

CAMLprim value ocaml_janet_length(value x_value) {
  CAMLparam1(x_value);
  CAMLreturn(Val_int(JANET_TRY(int32_t, janet_length(Janet_val(x_value)))));
}

CAMLprim value ocaml_janet_get(value ds_value, value key_value) {
  CAMLparam2(ds_value, key_value);
  CAMLreturn(alloc_janet(
      JANET_TRY(Janet, janet_get(Janet_val(ds_value), Janet_val(key_value)))));
}

CAMLprim value ocaml_janet_tuple_n(value values_value, value n_value) {
  CAMLparam2(values_value, n_value);
  int32_t n = Int_val(n_value);
  Janet *values = janet_malloc(sizeof(Janet) * n);
  for (int32_t i = 0; i < n; i++) {
    values[i] = Janet_val(Field(values_value, i));
  }
  JanetTuple tuple;
  JanetTryState state;
  JanetSignal signal = CATCH(&state, tuple = janet_tuple_n(values, n));
  janet_free(values);
  raise_if_panicked(&state, signal);
  CAMLreturn(alloc_janet(janet_wrap_tuple(tuple)));
}

CAMLprim value ocaml_janet_table_to_struct(value table_value) {
  CAMLparam1(table_value);
  CAMLreturn(alloc_janet(janet_wrap_struct(JANET_TRY(
      JanetStruct,
      janet_table_to_struct(janet_unwrap_table(Janet_val(table_value)))))));
}

CAMLprim value ocaml_janet_buffer(value capacity_value) {
  CAMLparam1(capacity_value);
  CAMLreturn(alloc_janet(janet_wrap_buffer(
      JANET_TRY(JanetBuffer *, janet_buffer(Int_val(capacity_value))))));
}

CAMLprim value ocaml_janet_buffer_push_bytes(value buffer_value,
                                             value string_value,
                                             value len_value) {
  CAMLparam3(buffer_value, string_value, len_value);
  PROTECT(janet_buffer_push_bytes(janet_unwrap_buffer(Janet_val(buffer_value)),
                                  OCAML_BYTES(string_value),
                                  Int_val(len_value)));
  CAMLreturn(Val_unit);
}

CAMLprim value ocaml_janet_to_string(value x_value) {
  CAMLparam1(x_value);
  CAMLreturn(alloc_janet(janet_wrap_string(
      JANET_TRY(JanetString, janet_to_string(Janet_val(x_value))))));
}

CAMLprim value ocaml_janet_description(value x_value) {
  CAMLparam1(x_value);
  CAMLreturn(alloc_janet(janet_wrap_string(
      JANET_TRY(JanetString, janet_description(Janet_val(x_value))))));
}

CAMLprim value ocaml_janet_pretty(value buffer_value, value depth_value,
                                  value flags_value, value x_value) {
  CAMLparam4(buffer_value, depth_value, flags_value, x_value);
  CAMLreturn(alloc_janet(janet_wrap_buffer(JANET_TRY(
      JanetBuffer *, janet_pretty(janet_unwrap_buffer(Janet_val(buffer_value)),
                                  Int_val(depth_value), Int_val(flags_value),
                                  Janet_val(x_value))))));
}

CAMLprim value ocaml_janet_setdyn(value name_value, value x_value) {
  CAMLparam2(name_value, x_value);
  PROTECT(janet_setdyn(String_val(name_value), Janet_val(x_value)));
  CAMLreturn(Val_unit);
}
