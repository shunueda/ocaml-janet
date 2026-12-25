open! Core

exception Error of Value.data

let create ~vm f =
  Handle.create ~vm (fun () ->
      Trampoline.closure (fun args ->
          match
            Array.to_list args
            |> List.map ~f:(fun raw -> Handle.create ~vm (fun () -> raw))
            |> f |> Value.Private.to_raw
          with
          | raw ->
              Result.Ok raw
          | exception Error data ->
              Result.Error (Value.Private.to_raw data)
          | exception exn ->
              Result.Error (Value.Private.to_raw (String (Exn.to_string exn))) ) )
  |> Value.view
