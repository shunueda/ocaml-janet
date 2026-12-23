open! Core

exception Error of Value.data

let create ~vm:_ f =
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
          Result.Error
            (let s = Exn.to_string exn in
             Raw.stringv s (String.length s) ) )
  |> Value.Private.of_raw |> Value.view
