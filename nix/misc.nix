{ inputs, ... }: {
  perSystem = { system, ... }: {
    _module.args = {
      pkgs = import inputs.nixpkgs {
        inherit system;
        overlays = [ inputs.dune2nix.overlays.dune ];
      };
    };
  };
}
