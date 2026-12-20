{ inputs, ... }: {
  perSystem = { ... }: {
    codegen = {
      enable = true;
      root = ../.;
      files = {
        "vendor/janet/".source = "${inputs.janet}/";
      };
    };
  };
}
