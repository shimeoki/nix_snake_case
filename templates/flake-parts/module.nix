{ lib, ... }: {
  perSystem = { pkgs, ... }: {
    packages.default = lib.mk_force pkgs.hello;
  };
}
