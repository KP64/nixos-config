{
  den.default.nixos = { config, lib, ... }: {
    i18n.extraLocales =
      config.home-manager.users
      |> builtins.attrValues
      |> map (u: u.home.language |> lib.filterAttrs (_: v: v != null) |> builtins.attrValues)
      |> lib.flatten
      |> lib.unique
      |> map (l: "${l}/UTF-8");
  };
}
