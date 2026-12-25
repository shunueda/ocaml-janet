open! Core

type t = Value.function_

let pcall f args =
  let raw = Value.Private.(to_raw (of_function f)) in
  let vm = Value.Private.(vm (of_function f)) in
  let janet = Raw.wrap_nil () in
  let fiber = Raw.wrap_nil () in
  let flag =
    Raw.pcall raw (List.length args)
      (args |> List.map ~f:Value.Private.to_janet |> Core.Array.of_list)
      janet fiber
  in
  let result = Value.Private.of_raw ~vm janet in
  if flag = Raw.signal_ok then Ok result else Error result

let pcall_exn f args =
  match pcall f args with
  | Ok v ->
      v
  | Error e ->
      e |> Value.to_string |> Error.of_string |> Error.raise
