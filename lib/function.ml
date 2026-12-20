open! Core

type t = Value.function_

let pcall f args =
  let janet = Raw.wrap_nil () in
  let fiber = Raw.wrap_nil () in
  let flag =
    Raw.pcall
      (Value.Private.of_function f |> Value.Private.to_janet)
      (List.length args)
      (args |> List.map ~f:Value.Private.to_janet |> Array.of_list)
      janet fiber
  in
  let result = janet |> Value.Private.of_janet in
  if flag = Raw.signal_ok then Ok result else Error result

let pcall_exn f args =
  match pcall f args with Ok v -> v | Error _ -> failwith "TODO"
