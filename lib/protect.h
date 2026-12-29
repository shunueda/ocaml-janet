/*
 * Turns Janet panics into OCaml exceptions. I'm _extremely_ not confident about
 * this!
 *
 * Problem: Janet `longjmp`s on panic, and we need to prevent that from
 * crossing OCaml <-> C boundary, because it will skip the normal OCaml cleanup
 * process during unwind, and we will end up in a corrupt runtime states. We
 * need _some_ way to capture jumps and wrap them into values.
 *
 * Alternatives considered:
 *  1. `JANET_TOP_LEVEL_SIGNAL`: catches only top-level, loses the error value.
 *  2. Interposing longjmp: I _think_ it worked but it relies on internals and I
 *  felt like I was inviting more problems.
 */

#ifndef OCAML_JANET_PROTECT_H
#define OCAML_JANET_PROTECT_H

#include "convert.h"
#include <caml/callback.h>
#include <caml/fail.h>

// Must match with that of registered name during VM initialization.
#define PANIC_EXN "ocaml_janet_panic"

static inline void raise_janet_panic(Janet error) {
  const value *exn = caml_named_value(PANIC_EXN);
  if (exn == NULL) {
    caml_failwith(
        "Internal error! No registered exception with name: " PANIC_EXN);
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

static inline void restore_depth(JanetTryState *state) {
  JanetTryState current;
  janet_try_init(&current);
  current.stackn = state->stackn;
  janet_restore(&current);
}

#define PROTECT(statement)                                                     \
  do {                                                                         \
    JanetTryState protect_state_;                                              \
    JanetSignal protect_signal_ = janet_try(&protect_state_);                  \
    if (!protect_signal_) {                                                    \
      restore_depth(&protect_state_);                                          \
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
