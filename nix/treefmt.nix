{
  perSystem.treefmt = {
    programs = {
      # keep-sorted start block=yes
      actionlint.enable = true;
      clang-format.enable = true;
      flake-edit.enable = true;
      keep-sorted.enable = true;
      mdsh.enable = true;
      nixfmt = {
        enable = true;
        strict = true;
      };
      ocamlformat.enable = true;
      # keep-sorted end
    };
    settings.global.excludes = [
      "janet.opam"
      "vendor/**"
    ];
  };
}
