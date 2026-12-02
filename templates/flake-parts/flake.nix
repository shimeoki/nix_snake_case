{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    nix_snake_case.url = "github:yunfachi/nix_snake_case";
  };

  outputs =
    inputs':
    let
      inputs = inputs' // {
        nixpkgs = inputs'.nixpkgs // {
          lib = inputs'.nixpkgs.lib.extend (
            _: prev: inputs'.nix_snake_case.lib.snakify_attrs { target = prev; }
          );
        };
      };
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" ];

      imports = map inputs.nix_snake_case.lib.snake_import [
        ./module.nix
      ];
    };
}
