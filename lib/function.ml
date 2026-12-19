open! Core

type t = Value.function_

let pcall f args =
  let janet = Janet_raw.wrap_nil () in
  let fiber = Janet_raw.wrap_nil () in
  let res = Janet_raw.pcall
    (Value.Private.of_function f |> Value.Private.to_janet)
    (List.length args)
    (args |> List.map ~f:Value.Private.to_janet |> Array.of_list)
      janet fiber
  in
  res
