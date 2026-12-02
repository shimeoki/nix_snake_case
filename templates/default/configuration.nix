{ inputs, ... }: {
  imports = map inputs.nix_snake_case.lib.snake_import [
    ./hardware-configuration.nix
  ];

  nixpkgs.hostPlatform = builtins.concat_strings_sep "-" [
    "x${to_string 86}_64"
    "linux"
  ];
  system.stateVersion = "25.11";
}
