#ifndef OCAML_JANET_STUBS_H
#define OCAML_JANET_STUBS_H

#include "janet.h"
#include <caml/alloc.h>
#include <caml/callback.h>
#include <caml/custom.h>
#include <caml/fail.h>
#include <caml/memory.h>
#include <caml/mlvalues.h>
#include <stdint.h>
#include <string.h>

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

static inline value alloc_janet(Janet j) {
  value v = caml_alloc_custom(&janet_custom_ops, sizeof(Janet), 0, 1);
  Janet_val(v) = j;
  return v;
}

#define JanetVM_val(v) (*((JanetVM **)Data_custom_val(v)))

static struct custom_operations janet_vm_custom_ops = {
    "janet_vm",
    custom_finalize_default,
    custom_compare_default,
    custom_hash_default,
    custom_serialize_default,
    custom_deserialize_default,
    custom_compare_ext_default,
    custom_fixed_length_default};

static inline value alloc_janet_vm(JanetVM *vm) {
  value v = caml_alloc_custom(&janet_vm_custom_ops, sizeof(JanetVM *), 0, 1);
  JanetVM_val(v) = vm;
  return v;
}

// For immutable byte arrays possibly containing NUL bytes
static inline value copy_janet_bytes(const uint8_t *bytes) {
  int32_t len = janet_string_length(bytes);
  return caml_alloc_initialized_string(len, (const char *)bytes);
}

static inline char *copy_ocaml_string(value v) {
  size_t len = caml_string_length(v);
  char *s = janet_malloc(len + 1);
  memcpy(s, String_val(v), len + 1);
  return s;
}

static inline char *copy_ocaml_string_option(value v) {
  return Is_some(v) ? copy_ocaml_string(Some_val(v)) : NULL;
}

#define OCAML_BYTES(v) ((const uint8_t *)String_val(v))

static inline void raise_janet_panic(Janet error) {
  const value *exn = caml_named_value("ocaml_janet_panic");
  if (exn == NULL) {
    caml_failwith("Janet panic");
  }
  JanetString message;
  JanetTryState state;
  if (!janet_try(&state)) {
    message = janet_to_string(error);
  } else {
    message = janet_cstring("<unprintable Janet error>");
  }
  janet_restore(&state);
  caml_raise_with_arg(*exn, copy_janet_bytes(message));
}

static inline void protect_finish(JanetTryState *state, JanetSignal signal) {
  janet_restore(state);
  if (signal) {
    raise_janet_panic(state->payload);
  }
}

#define PROTECT(statement)                                                     \
  do {                                                                         \
    JanetTryState protect_state_;                                              \
    JanetSignal protect_signal_ = janet_try(&protect_state_);                  \
    if (!protect_signal_) {                                                    \
      statement;                                                               \
    }                                                                          \
    protect_finish(&protect_state_, protect_signal_);                          \
  } while (0)

#define JANET_TRY(type, expr)                                                  \
  ({                                                                           \
    type janet_try_result_;                                                    \
    PROTECT(janet_try_result_ = (expr));                                       \
    janet_try_result_;                                                         \
  })

#endif
