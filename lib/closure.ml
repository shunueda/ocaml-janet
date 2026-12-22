open! Core

let create (_ : Vm.t) f =
  Trampoline.closure (fun args ->
      match
        args |> Core.Array.to_list
        |> List.map ~f:Value.Private.of_raw
        |> f |> Value.Private.wrap |> Value.Private.to_raw
      with
      | raw ->
          Ok raw
      | exception exn ->
          Error (Raw.stringv (Exn.to_string exn)) )
  |> Value.Private.of_raw |> Value.view
