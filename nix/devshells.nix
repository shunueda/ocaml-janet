{
  perSystem = { pkgs, lib, ... }: {
    devshells.default = {
      packages = with pkgs; [
        dune
        janet

        # LSPs
        nixd
        libclang

        # For ocaml-base-compiler
        clang
        libllvm
        gnumake
      ];
      env = lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
        {
          name = "SDKROOT";
          value = pkgs.apple-sdk.sdkroot;
        }
      ];
    };
  };
}
