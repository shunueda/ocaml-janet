{ inputs, ... }: {
  perSystem = { pkgs, ... }: {
    codegen = {
      enable = true;
      root = ../.;
      files = {
        "janet.opam".source = pkgs.stdenv.mkDerivation {
          name = "janet.opam";
          src = ../dune-project;
          dontUnpack = true;
          nativeBuildInputs = with pkgs; [
            dune
            ocaml
            opam
          ];
          buildPhase = ''
            cat $src > dune-project
            echo '(generate_opam_files true)' >> dune-project
            dune build janet.opam
          '';
          doCheck = true;
          checkPhase = ''
            opam lint _build/default/janet.opam
          '';
          installPhase = ''
            cp _build/default/janet.opam $out
          '';
        };
        "vendor/janet/".source = "${inputs.janet}/";
      };
    };
  };
}
