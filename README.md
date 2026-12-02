<h1>
  nix_snake_case
  <img src="./assets/button_0_nixos_certified.png" alt="0% NixOS Certified" width="88" height="31" align="right">
  <img src="./assets/button_eelco_hates_this.png" alt="Eelco HATES this (I hope so)" width="88" height="31" align="right">
</h1>

Have you ever wanted to use `snake_case` in Nix? No? Neither do I. Anyway, here it is.

<table>
<tr><th>before</th><th>after</th></tr>
<tr>
<td><pre lang="nix"><code>{ lib }:
let
  p = ./flake.nix;
  d = dirOf p;
  fs = builtins.attrNames (builtins.readDir d);
  n = builtins.length fs;
in
{
  file = baseNameOf p;
  first = lib.escapeXML (builtins.head fs);
  label = "${toString n} files in ${toString d}";
}
</code></pre></td>
<td><pre lang="nix"><code>{ lib }:
let
  p = ./flake.nix;
  d = dir_of p;
  fs = builtins.attr_names (builtins.read_dir d);
  n = builtins.length fs;
in
{
  file = base_name_of p;
  first = lib.escape_xml (builtins.head fs);
  label = "${to_string n} files in ${to_string d}";
}
</code></pre></td>
</tr>
</table>

## Usage

Add the library to your flake inputs:

```nix
{
  inputs.nix_snake_case.url = "github:yunfachi/nix_snake_case";
}
```

There are basic usage examples in [`./templates`](./templates).

### Extend `nixpkgs.lib`

Extend `nixpkgs.lib` before using it. The original names are kept by default.

```nix
{
  outputs = inputs':
    let
      inputs = inputs' // {
        nixpkgs = inputs'.nixpkgs // {
          lib = inputs'.nixpkgs.lib.extend (_: prev:
            inputs'.nix_snake_case.lib.snakify_attrs {
              target = prev;
            }
          );
        };
      };
    in
    {
      nixosConfigurations.my-machine = inputs.nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = map inputs.nix_snake_case.lib.snake_import [
          ./configuration.nix
          ./hardware-configuration.nix
        ];
      };
    };
}
```

NixOS modules can now use names such as `lib.mk_force` and `lib.strings.concat_strings_sep`.

### Use with flake-parts

For flake-parts, extend `inputs.nixpkgs.lib` before passing `inputs` to `mkFlake`:

```nix
{
  outputs = inputs':
    let
      inputs = inputs' // {
        nixpkgs = inputs'.nixpkgs // {
          lib = inputs'.nixpkgs.lib.extend (_: prev:
            inputs'.nix_snake_case.lib.snakify_attrs {
              target = prev;
            }
          );
        };
      };
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } ({ ... }: {
      systems = [ "x86_64-linux" ];

      perSystem = { lib, pkgs, ... }: {
        packages.default = lib.mk_force pkgs.hello;
      };

      imports = map inputs.nix_snake_case.lib.snake_import [
        ./module.nix
      ];
    });
}
```

### Use `snake_import` for builtins and top-level primops

`snake_import` evaluates a Nix expression file with `snake_case` aliases for builtins and top-level primops. Nested Nix-language `import` and `scopedImport` calls use the same scope.

```nix
{ inputs, ... }:
{
  imports = map inputs.nix_snake_case.lib.snake_import [
    ./module-one.nix
    ./module-two.nix
  ];
}
```

Inside an imported file:

```nix
{
  files = builtins.attr_names (builtins.read_dir ./.);
  json = to_string (builtins.from_json ''{"private_key": 4}'').private_key;
}
```

`import`, `scopedImport`, and `scoped_import` are provided through the modified scope, including under `builtins`, so nested imports keep using the same aliases. It does not intercept a module system's `imports` option automatically.

## Library

### `to_snake_case`

Converts a `camelCase` string to `snake_case`:

```nix
to_snake_case "parseJSONFile"
# "parse_json_file"
```

### `snakify_attrs`

Adds `snake_case` aliases to an attribute set recursively:

```nix
snakify_attrs {
  target = pkgs.lib;
  keep_original = true;
  depth = 0;
  skip = [ "systems" "maintainers" "platforms" "foo.barBaz" ];
}
```

Arguments:

- `target`: attribute set to transform.
- `keep_original`: keep original names alongside aliases. Defaults to `true`.
- `depth`: maximum number of levels to transform. `0` means unlimited; `1` transforms only the top-level names. Defaults to `0`.
- `skip`: dot-separated paths, relative to `target`, at which recursion stops. Defaults to `[ "systems" "maintainers" "platforms" ]`.

A matching `skip` path prevents recursion into its value, but the attribute itself is still renamed or aliased normally. For example, `foo.barBaz` skips processing the value of `barBaz`, but does not prevent the `bar_baz` alias from being created.

Attribute names pointing to sets containing `outPath` or `__functor` are still renamed or aliased normally. The sets themselves are left untouched: their attributes are neither renamed nor aliased, and their values are not traversed recursively.

### `snake_import`

Imports a Nix expression file using a scope with `snake_case` aliases for builtins and primops, and propagates that scope through nested imports.
