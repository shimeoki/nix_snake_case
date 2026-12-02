{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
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
    {
      nixosConfigurations.my-machine = inputs.nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = map inputs.nix_snake_case.lib.snake_import [ ./configuration.nix ];
      };
    };
}
