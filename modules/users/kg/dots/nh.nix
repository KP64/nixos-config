{
  den.aspects.kg.homeManager =
    {
      osConfig ? null,
      host,
      ...
    }:
    {
      programs.nh = {
        enable = !host.isServer;
        clean = {
          enable = !osConfig.programs.nh.clean.enable or false;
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
