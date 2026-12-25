{
  den.aspects.kg.homeManager = { host, ... }: {
    programs.fd = {
      enable = !host.isServer;
      hidden = true;
    };
  };
}
