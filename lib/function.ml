open! Core

type t = Value.function_

let pcall f args =
  let janet = Raw.wrap_nil () in
  let fiber = Raw.wrap_nil () in
  let flag =
    Raw.pcall
      (Value.Private.of_function f |> Value.Private.to_raw)
      (List.length args)
      ( args
      |> List.map ~f:(Fn.compose Value.Private.to_raw Value.Private.wrap)
      |> Core.Array.of_list )
      janet fiber
  in
  let result = janet |> Value.Private.of_raw in
  if flag = Raw.signal_ok then Ok result else Error result

let pcall_exn f args =
  match pcall f args with
  | Ok v ->
      v
  | Error e ->
      e |> Value.to_string |> Error.of_string |> Error.raise
