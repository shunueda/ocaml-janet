open! Core

type t = Janet_raw.env 

let create vm = Janet_raw.core_env ()

let dostring ~str ~source env = Janet_raw.dostring env str source
