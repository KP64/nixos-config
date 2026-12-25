{
  flake-file.inputs.bedrock-on-linux = {
    url = "github:Wyze3306/BedrockOnLinux";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.kg =
    { host, lib, ... }:
    lib.optionalAttrs (!host.isServer && host.isGraphical && host.isGamingCapable) {
      persistHome = { config, ... }: {
        directories = [
          "${config.xdg.dataHome}/bedrock-on-linux"
        ]
        ++ lib.optional config.programs.prismlauncher.enable "${config.xdg.dataHome}/PrismLauncher";
      };

      homeManager = { inputs', ... }: {
        programs.prismlauncher.enable = true;
        home.packages = [ inputs'.bedrock-on-linux.packages.default ];
      };
    };
}
