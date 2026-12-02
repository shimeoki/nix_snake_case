let
  upperChars = [
    "A"
    "B"
    "C"
    "D"
    "E"
    "F"
    "G"
    "H"
    "I"
    "J"
    "K"
    "L"
    "M"
    "N"
    "O"
    "P"
    "Q"
    "R"
    "S"
    "T"
    "U"
    "V"
    "W"
    "X"
    "Y"
    "Z"
  ];
  lowerChars = [
    "a"
    "b"
    "c"
    "d"
    "e"
    "f"
    "g"
    "h"
    "i"
    "j"
    "k"
    "l"
    "m"
    "n"
    "o"
    "p"
    "q"
    "r"
    "s"
    "t"
    "u"
    "v"
    "w"
    "x"
    "y"
    "z"
  ];
  toLower = builtins.replaceStrings upperChars lowerChars;

  toSnakeCase =
    string:
    let
      applySplit =
        regex: input:
        builtins.concatStringsSep "" (
          builtins.map (part: if builtins.isString part then part else builtins.concatStringsSep "_" part) (
            builtins.split regex input
          )
        );

      step1 = applySplit "([A-Z]+)([A-Z][a-rt-z]|[A-Z]s[a-z])" string;
      step2 = applySplit "([a-z0-9])([A-Z])" step1;
    in
    toLower step2;

  snakifyAttrs =
    {
      target,
      keep_original ? true,
      depth ? 0,
      skip ? [
        "systems"
        "maintainers"
        "platforms"
      ],
    }:
    let
      transform =
        prefix: recurse: attrs:
        if !(builtins.isAttrs attrs) || attrs ? outPath || attrs ? __functor then
          attrs
        else
          let
            names = builtins.attrNames attrs;

            getValue =
              name: value:
              let
                path = if prefix == "" then name else "${prefix}.${name}";
              in
              if builtins.elem path skip then value else recurse path value;

            updated = builtins.mapAttrs getValue attrs;

            renamed = builtins.listToAttrs (
              builtins.map (name: {
                name = toSnakeCase name;
                value = updated.${name};
              }) names
            );
          in
          if keep_original then renamed // updated else renamed;

      goUnlimited = prefix: attrs: transform prefix goUnlimited attrs;

      goLimited =
        remaining: prefix: attrs:
        if remaining == 0 then attrs else transform prefix (goLimited (remaining - 1)) attrs;
    in
    if depth <= 0 then goUnlimited "" target else goLimited depth "" target;

  snakeImport =
    let
      globalBuiltins = [
        "baseNameOf"
        "derivationStrict"
        "dirOf"
        "fetchGit"
        "fetchMercurial"
        "fetchTarball"
        "fromTOML"
        "isNull"
        "removeAttrs"
        "scopedImport"
        "toString"
      ];

      snakeBuiltins = snakifyAttrs {
        target = builtins;
        depth = 0;
        skip = [ ];
      };

      extraGlobals = builtins.listToAttrs (
        builtins.concatMap (
          name:
          if builtins.hasAttr name builtins then
            [
              {
                name = toSnakeCase name;
                value = builtins.getAttr name builtins;
              }
            ]
          else
            [ ]
        ) globalBuiltins
      );

      scopedImport = extraScope: builtins.scopedImport (scope // extraScope);

      scope = extraGlobals // {
        inherit scopedImport;

        import = builtins.scopedImport scope;
        scoped_import = scopedImport;

        builtins = snakeBuiltins // {
          inherit scopedImport;
          scoped_import = scopedImport;
        };
      };
    in
    scopedImport scope;

in
{
  inherit toSnakeCase snakifyAttrs snakeImport;
  to_snake_case = toSnakeCase;
  snakify_attrs = snakifyAttrs;
  snake_import = snakeImport;
}
