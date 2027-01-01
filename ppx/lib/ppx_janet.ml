open Ppxlib

let () =
  (* Transformation *)
  let rule = Context_free.Rule.extension Inline.extension in
  Driver.register_transformation ~rules:[rule] "ppx_janet" ;
  (* Deriving *)
  let janet_of =
    Deriving.add "janet_of"
      ~str_type_decl:(Deriving.Generator.V2.make_noarg Janet_of.str_type_decl)
      ~sig_type_decl:(Deriving.Generator.V2.make_noarg Janet_of.sig_type_decl)
  in
  let of_janet =
    Deriving.add "of_janet"
      ~str_type_decl:(Deriving.Generator.V2.make_noarg Of_janet.str_type_decl)
      ~sig_type_decl:(Deriving.Generator.V2.make_noarg Of_janet.sig_type_decl)
  in
  let (_ : Deriving.t) = Deriving.add_alias "janet" [janet_of; of_janet] in
  ()
