{
  den.aspects.kg = { host, ... }: {
    homeManager.programs.fd = {
      enable = !host.isServer;
      hidden = true;
    };
  };
}
