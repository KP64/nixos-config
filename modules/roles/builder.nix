toplevel@{ den, lib, ... }:
{
  den.default.nixos = { host, ... }: {
    boot.binfmt.emulatedSystems =
      toplevel.config.lib.flake.util.hostsWith (h: h.class == "nixos")
      ++ (den.homes |> builtins.attrValues |> builtins.concatMap builtins.attrValues)
      |> map (e: e.system)
      |> builtins.filter (system: system != host.system)
      |> lib.unique
      |> lib.optionals host.isBuilder;
  };
}
