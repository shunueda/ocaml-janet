open Ppxlib

let () =
  (* Transformation *)
  let rule = Context_free.Rule.extension Inline.extension in
  Driver.register_transformation ~rules:[rule] "ppx_janet" ;
  (* Deriving *)
  let (_ : Deriving.t) =
    Deriving.add "janet"
      ~str_type_decl:(Deriving.Generator.V2.make_noarg Derive.generator)
      ~sig_type_decl:
        (Deriving.Generator.V2.make_noarg Derive.signature_generator)
  in
  ()
