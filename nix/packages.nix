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
            ../demo
            ../lib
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

      packages = {
        default = package;
        janet = package;
      };
    };
}
