open! Core

let%expect_test "Write Janet inline" =
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  (* PEGs are a killer feature of Janet: parsers built into the language.
     Example from https://janet.guide/pegular-expressions *)
  let parse input =
    {%janet|
      (peg/match
        ~(any (+ (/ "↑" :up)
                 (/ "↓" :down)
                 (/ "←" :left)
                 (/ "→" :right)
                 (/ "A" :a)
                 (/ "B" :b)
                 (/ "START" :start)
                 1))
        %{String input})
    |}
      env
  in
  print_endline (Janet.Value.to_string_hum (parse "↑↑↓↓←→←→ B A START")) ;
  [%expect {| @[:up :up :down :down :left :right :left :right :b :a :start] |}]

let%expect_test "Derive conversions from Janet" =
  let module Config = struct
    type t =
      { host: string
      ; port: int
      ; timeout: float
      ; tags: string list
      ; proxy: string option }
    [@@deriving sexp_of, of_janet]
  end in
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  (* Janet makes a great config format: like JSON, but with comments and code *)
  let file =
    {|
      {:host "localhost"
       :port 8080
       :timeout (* 5 60) # 5 minutes
       :tags ["web" "staging"]}
    |}
  in
  let config = Janet.Env.dostring_exn env file |> Config.t_of_janet in
  print_s [%sexp (config : Config.t)] ;
  [%expect
    {| ((host localhost) (port 8080) (timeout 300) (tags (web staging)) (proxy ())) |}]

let%expect_test "Derive conversions to Janet" =
  let module Order = struct
    type t = {country: string; total: float} [@@deriving janet_of]
  end in
  Janet.Vm.with_
  @@ fun vm ->
  let env = Janet.Env.create ~vm in
  (* Users can script your program without recompiling it *)
  let script =
    {|
      (defn shipping [order]
        (if (or (= (order :country) "US") (> (order :total) 50))
          0
          4.99))
    |}
  in
  (* Load the script *)
  let (_ : Janet.Value.t) = Janet.Env.dostring_exn env script in
  let shipping order = {%janet|(shipping %{order#Order})|} env in
  print_s [%sexp (shipping {country= "JP"; total= 20.} : Janet.Value.t)] ;
  print_s [%sexp (shipping {country= "US"; total= 20.} : Janet.Value.t)] ;
  [%expect {|
    4.99
    0
    |}]
