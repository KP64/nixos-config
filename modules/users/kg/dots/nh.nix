{
  den.aspects.kg.homeManager = { host, ... }: {
    programs.nh = {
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
