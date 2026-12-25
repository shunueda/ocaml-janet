open! Core

exception Error of Value.data

let create ~vm f =
  Trampoline.closure (fun args ->
      match
        args |> Core.Array.to_list
        |> List.map ~f:(Handle.create ~vm)
        |> f |> Value.Private.to_raw
      with
      | raw ->
          Result.Ok raw
      | exception Error data ->
          Result.Error (Value.Private.to_raw data)
      | exception exn ->
          Result.Error
            (let s = Exn.to_string exn in
             Raw.stringv s (String.length s) ) )
  |> Handle.create ~vm |> Value.view
