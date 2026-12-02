{
  outputs = _: {
    lib = import ./lib.nix;

    templates = {
      default = {
        path = ./templates/default;
        description = "NixOS flake";
      };

      flake-parts = {
        path = ./templates/flake-parts;
        description = "flake-parts flake";
      };
    };
  };
}
