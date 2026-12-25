open! Core

let ( let@ ) f k = f k

let with_env f = Janet.Vm.with_ (fun vm -> f (vm, Janet.Env.create ~vm))

let create_env () =
  let vm = Janet.Vm.create () in
  (vm, Janet.Vm.run vm (fun () -> Janet.Env.create ~vm))

let eval env str = Janet.Env.dostring_exn env str

let print_value value = print_s [%sexp (value : Janet.Value.t)]

let print_raises f =
  match f () with
  | _ ->
      print_endline "no error"
  | exception exn ->
      print_s [%sexp (exn : exn)]
