open! Core

type t = Value.function_

let pcall f args =
  let janet = Janet_raw.wrap_nil () in
  let fiber = Janet_raw.wrap_nil () in
  let flag =
    Janet_raw.pcall
      (Value.Private.of_function f |> Value.Private.to_janet)
      (List.length args)
      (args |> List.map ~f:Value.Private.to_janet |> Array.of_list)
      janet fiber
  in
  let result = janet |> Value.Private.of_janet in
  if flag = Janet_raw.signal_ok then Ok result else Error result

let pcall_exn f args =
  match pcall f args with Ok v -> v | Error _ -> failwith "TODO"
