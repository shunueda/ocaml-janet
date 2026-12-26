{
  inputs = {
    # keep-sorted start block=yes
    codegen = {
      url = "github:anteriorcore/codegen";
      inputs.flake-parts.follows = "flake-parts";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.systems.follows = "systems";
      inputs.treefmt-nix.follows = "treefmt-nix";
    };
    devshell = {
      url = "github:numtide/devshell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dune2nix = {
      url = "github:anteriorcore/dune2nix";
      inputs.devshell.follows = "devshell";
      inputs.flake-parts.follows = "flake-parts";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.systems.follows = "systems";
      inputs.treefmt-nix.follows = "treefmt-nix";
    };
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    janet = {
      # One commit after the v1.43.1 release, fixes critical bug in dostring
      url = "github:janet-lang/janet?rev=618d4e06f1550cb6583e9f99df29060343901af5";
      flake = false;
    };
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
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
        ./nix/codegen.nix
        ./nix/devshells.nix
        ./nix/misc.nix
        ./nix/packages.nix
        ./nix/treefmt.nix
        inputs.codegen.flakeModules.default
        inputs.devshell.flakeModule
        inputs.treefmt-nix.flakeModule
        # keep-sorted end
      ];
    };
}
