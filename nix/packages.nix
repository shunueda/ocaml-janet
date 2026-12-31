{ inputs, ... }: {
  perSystem =
    { pkgs, ... }:
    let
      dune2nix = pkgs.callPackage inputs.dune2nix.lib.dune2nix { };

      package = dune2nix.mkDuneProject {
        duneRoot = ../.;
        src = pkgs.lib.fileset.toSource {
          root = ../.;
          fileset = pkgs.lib.fileset.unions [
            ../dune-project
            ../dune.lock
            ../janet.opam
            ../janet.opam.template
            ../ppx_janet.opam
            ../ppx_janet.opam.template
            ../demo
            ../lib
            ../ppx
            ../test
            ../vendor
          ];
        };
        buildInputs = [ pkgs.zstd ];

        doCheck = true;

        duneSeparateDeps = true;
        duneTreeshakeDeps = true;
      };
    in
    {
      checks.janet = package;

      apps.demo = {
        type = "app";
        program = "${package}/bin/ocaml-janet-demo";
        meta.description = "Janet REPL with a function written in OCaml";
      };

      packages = {
        default = package;
        janet = package;
      };
    };
}
