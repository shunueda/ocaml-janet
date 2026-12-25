open! Core

exception Error of Value.data

let create ~vm f =
  Trampoline.closure (fun args ->
      match
        args |> Core.Array.to_list
        |> List.map ~f:(Value.Private.of_raw ~vm)
        |> f |> Value.Private.to_janet
      with
      | raw ->
          Result.Ok raw
      | exception Error data ->
          Result.Error (Value.Private.to_janet data)
      | exception exn ->
          Result.Error
            (let s = Exn.to_string exn in
             Raw.stringv s (String.length s) ) )
  |> Value.Private.of_raw ~vm |> Value.view
