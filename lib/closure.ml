open! Core

exception Error of Value.data

let create (_ : Vm.t) f =
  Trampoline.closure (fun args ->
      match
        args |> Core.Array.to_list
        |> List.map ~f:Value.Private.of_raw
        |> f |> Value.Private.wrap |> Value.Private.to_raw
      with
      | raw ->
          Result.Ok raw
      | exception Error data ->
          Result.Error (Value.Private.wrap data |> Value.Private.to_raw)
      | exception exn ->
          Result.Error (Raw.stringv (Exn.to_string exn)) )
  |> Value.Private.of_raw |> Value.view
