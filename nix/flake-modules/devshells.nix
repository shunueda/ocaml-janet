{
  perSystem = { pkgs, ... }: {
    devshells.default = {
      packages = with pkgs; [
        janet

        # LSPs
        nixd
        libclang

        # For ocaml-base-compiler
        clang
        libllvm
        gnumake
      ];
    };
  };
}
