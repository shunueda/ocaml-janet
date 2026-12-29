/* Conversion helpers between OCaml and Janet representations. */

#ifndef OCAML_JANET_CONVERT_H
#define OCAML_JANET_CONVERT_H

#include "janet.h"
#include <caml/alloc.h>
#include <caml/custom.h>
#include <caml/mlvalues.h>
#include <stdint.h>
#include <string.h>

#define Janet_val(v) (*((Janet *)Data_custom_val(v)))

static struct custom_operations janet_custom_ops = {
    .identifier = "janet",
};

static inline value alloc_janet(Janet j) {
  value v = caml_alloc_custom(&janet_custom_ops, sizeof(Janet), 0, 1);
  Janet_val(v) = j;
  return v;
}

static inline value alloc_janet_fiber_option(JanetFiber *fiber) {
  return fiber == NULL ? Val_none
                       : caml_alloc_some(alloc_janet(janet_wrap_fiber(fiber)));
}

#define JanetVM_val(v) (*((JanetVM **)Data_custom_val(v)))

static struct custom_operations janet_vm_custom_ops = {
    .identifier = "janet_vm",
};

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

#endif
