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

// Prefix for internal bugs
#define BUG_PREFIX "ocaml-janet: BUG: "

// Must match with that of registered name during VM initialization.
#define PANIC_EXN "ocaml_janet_panic"

// Rendered to a string right away, since nothing keeps the error value alive
// afterwards.
static inline void raise_janet_panic(Janet error) {
  const value *exn = caml_named_value(PANIC_EXN);
  if (exn == NULL) {
    caml_failwith(BUG_PREFIX "no registered exception named " PANIC_EXN);
  }
  JanetTryState state;
  const JanetString message = !janet_try(&state)
                                  ? janet_to_string(error)
                                  : janet_cstring("<unprintable Janet error>");
  janet_restore(&state);
  caml_raise_with_arg(*exn, copy_janet_bytes(message));
}

// Entering a try counts as one level of Janet's stack depth. But evaluating
// code only runs the event loop at depth 0, so our try would turn that off.
// This puts the depth back and keeps the try active -- saving and restoring a
// state is _seems_ to be the only public way to set it.
static inline void restore_depth(JanetTryState *state) {
  JanetTryState current;
  janet_try_init(&current);
  // Restore the stack depth
  current.stackn = state->stackn;
  janet_restore(&current);
}

// Runs a statement and returns the signal it panicked with, or 0. Use this
// directly when there is something to clean up before raising.
#define CATCH(state, statement)                                                \
  ({                                                                           \
    JanetSignal catch_signal_ = janet_try(state);                              \
    if (!catch_signal_) {                                                      \
      restore_depth(state);                                                    \
      statement;                                                               \
    }                                                                          \
    janet_restore(state);                                                      \
    catch_signal_;                                                             \
  })

static inline void raise_if_panicked(JanetTryState *state, JanetSignal signal) {
  if (signal) {
    raise_janet_panic(state->payload);
  }
}

// Runs a statement, raising an OCaml exception if it panics.
#define PROTECT(statement)                                                     \
  do {                                                                         \
    JanetTryState protect_state_;                                              \
    JanetSignal protect_signal_ = CATCH(&protect_state_, statement);           \
    raise_if_panicked(&protect_state_, protect_signal_);                       \
  } while (0)

// Protected call, but for an expression with a result.
#define JANET_TRY(type, expr)                                                  \
  ({                                                                           \
    type janet_try_result_;                                                    \
    PROTECT(janet_try_result_ = (expr));                                       \
    janet_try_result_;                                                         \
  })

#endif
