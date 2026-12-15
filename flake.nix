{
  inputs = {
    # keep-sorted start block=yes
    codegen = {
      url = "github:anteriorcore/codegen";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
      inputs.systems.follows = "systems";
      inputs.treefmt-nix.follows = "treefmt-nix";
    };
    devshell = {
      url = "github:numtide/devshell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    janet = {
      url = "github:janet-lang/janet/v1.43.1";
      flake = false;
    };
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    systems.url = "github:nix-systems/default";
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # keep-sorted end
  };
  outputs =
    { flake-parts, ... }@inputs:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = import inputs.systems;
      imports = [
        # keep-sorted start
        ./nix/flake-modules/codegen.nix
        ./nix/flake-modules/devshells.nix
        ./nix/flake-modules/misc.nix
        ./nix/flake-modules/treefmt.nix
        inputs.codegen.flakeModules.default
        inputs.devshell.flakeModule
        inputs.treefmt-nix.flakeModule
        # keep-sorted end
      ];
    };
}
