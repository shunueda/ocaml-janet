open Ppxlib

let () =
  let rule = Context_free.Rule.extension Inline.extension in
  Driver.register_transformation ~rules:[rule] "ppx_janet" ;
  let _ = Derive.init () in
  ()
