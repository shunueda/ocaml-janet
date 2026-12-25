open! Core

type t = Value.function_

let pcall f args =
  let raw = Handle.raw_exn f in
  let janet = Raw.wrap_nil () in
  let fiber = Raw.wrap_nil () in
  let args = Array.of_list_map args ~f:Value.Private.to_raw in
  let flag = Raw.pcall raw (Array.length args) args janet fiber in
  let result = Handle.derive f janet in
  if flag = Raw.signal_ok then Ok result else Error result

let pcall_exn f args =
  match pcall f args with
  | Ok v ->
      v
  | Error e ->
      e |> Value.to_string |> Error.of_string |> Error.raise
