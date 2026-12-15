toplevel@{ lib, ... }:
{
  den.default.nixos = { host, config, ... }: {
    boot.binfmt.emulatedSystems =
      let
        getArch = config: config.nixpkgs.hostPlatform.system;
        currentArch = getArch config;
      in
      toplevel.config.flake.nixosConfigurations
      |> builtins.attrValues
      |> map (machine: getArch machine.config)
      |> builtins.filter (arch: arch != currentArch)
      |> lib.unique
      |> lib.optionals host.isConfigBuilder;
  };
}
