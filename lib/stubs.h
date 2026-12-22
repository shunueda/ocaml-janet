#ifndef OCAML_JANET_STUBS_H
#define OCAML_JANET_STUBS_H

#include "janet.h"
#include <caml/alloc.h>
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

#define OCAML_BYTES(v) ((const uint8_t *)String_val(v))
#define OCAML_LENGTH(v) ((int32_t)caml_string_length(v))

#endif
