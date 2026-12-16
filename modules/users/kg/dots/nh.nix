{
  den.aspects.kg.homeManager = { config, ... }: {
    programs.nh = {
      enable = true;
      flake = "${config.home.homeDirectory}/nixos-config";
      clean = {
        enable = true;
        extraArgs = [
          "--keep"
          "5"
          "--keep-since"
          "4d"
        ];
      };
    };
  };
}
