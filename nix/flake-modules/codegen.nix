{ inputs, ... }: {
  perSystem = { pkgs, ... }: {
    config.codegen = {
      enable = true;
      root = ../..;
      files =
        let
          janet-amalgamated = pkgs.stdenv.mkDerivation {
            name = "janet";
            src = inputs.janet.outPath;
            postPatch = ''
              substituteInPlace janet.1 \
                --replace /usr/local/ $out/
            '';
            installPhase = ''
              mkdir -p $out
              cp build/c/janet.c build/janet.h $src/src/conf/janetconf.h $out
            '';
          };
        in
        {
          "vendor/".source = "${janet-amalgamated}/";
        };
    };
  };
}
