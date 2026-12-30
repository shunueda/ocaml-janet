open Ppxlib

let rule = Context_free.Rule.extension Inline.extension

let () = Driver.register_transformation ~rules:[rule] "ppx_janet"
