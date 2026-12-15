{
  den.aspects.kg.homeManager = { config, ... }: {
    programs.nh = {
      enable = true;
      clean = {
        enable = true;
        extraArgs = [
          "--keep"
          "5"
          "--keep-since"
          "4d"
        ];
      };
      flake = "${config.home.homeDirectory}/nixos-config";
    };
  };
}
