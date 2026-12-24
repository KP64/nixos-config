{
  den.aspects.kg = { host, ... }: {
    homeManager.programs.nh = {
      enable = !host.isServer;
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
