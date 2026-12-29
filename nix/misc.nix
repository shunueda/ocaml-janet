{ inputs, ... }: {
  perSystem = { system, pkgs, ... }: {
    _module.args = {
      pkgs = import inputs.nixpkgs {
        inherit system;
        overlays = [ inputs.dune2nix.overlays.dune ];
      };
    };

    checks = {
      check-markdown-links =
        pkgs.runCommand "check-markdown-links"
          {
            nativeBuildInputs = [
              pkgs.lychee
              pkgs.cacert
            ];
          }
          ''
            lychee ${../.} --offline --no-progress --include-fragments
            touch $out
          '';
    };
  };
}
