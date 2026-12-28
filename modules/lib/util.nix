{
  self,
  den,
  lib,
  ...
}:
{
  nix-lib.lib.util = {
    adminUsers = {
      type = with lib.types; functionTo (listOf attrs);
      fn = host: host.users |> builtins.attrValues |> builtins.filter (user: user.isAdmin);
      description = "Returns the admin users of a den host.";
    };

    hostsWith = {
      type = with lib.types; functionTo (listOf attrs);
      fn =
        cond:
        den.hosts
        |> builtins.attrValues
        |> builtins.concatMap builtins.attrValues
        |> builtins.filter cond;
      description = "Returns every den host, across all systems, that satisfies the passed in condition.";
    };

    toFlattenedByDots = {
      type = with lib.types; functionTo (attrsOf anything);
      fn =
        attrs:
        let
          flatten =
            prefix: attrs:
            lib.foldlAttrs (
              acc: name: value:
              let
                key = if prefix == "" then name else "${prefix}.${name}";
              in
              acc // (if builtins.isAttrs value then flatten key value else { ${key} = value; })
            ) { } attrs;
        in
        flatten "" attrs;
      description = ''
        Converts an Attribute Set to another set
        where each key is separated by a dot.
      '';
    };

    getAsset = {
      type = with lib.types; functionTo path;
      fn =
        {
          file,
          type,
          sha256,
        }:
        builtins.path {
          name = "asset-${file}";
          path = "${self}/assets/${type}/${file}";
          recursive = false;
          inherit sha256;
        };
      description = ''
        Takes in the type and name of the Icon to get.
      '';
    };

    getRelativePath = {
      type = with lib.types; functionTo nonEmptyStr;
      fn =
        path:
        let
          root = "${self}/";
          str = toString path;
        in
        lib.removePrefix root str
        |> lib.throwIfNot (lib.hasPrefix root str) "The path ${str} is not inside the flake"
        |> lib.throwIfNot (builtins.pathExists path) "The path ${str} does not exist";
      description = ''
        Returns the specified path relative to the root directory.
        If the path doesn't exist an error is thrown.
      '';
    };
  };
}
