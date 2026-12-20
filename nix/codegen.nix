{ inputs, ... }: {
  perSystem = { pkgs, ... }: {
    codegen = {
      enable = true;
      root = ../.;
      files =
        let
          janet-amalgamated = pkgs.stdenv.mkDerivation {
            name = "janet-amalgamated";
            src = inputs.janet.outPath;
            buildPhase = ''
              runHook preBuild
              make build/c/janet.c build/janet.h
              runHook postBuild
            '';
            installPhase = ''
              runHook preInstall
              mkdir -p $out
              cp build/c/janet.c build/janet.h src/conf/janetconf.h LICENSE $out
              runHook postInstall
            '';
          };
        in
        {
          "vendor/janet/src/".source = "${janet-amalgamated}/";
        };
    };
  };
}
