{
  den.aspects.kg = { host, ... }: {
    homeManager.programs.zoxide = {
      enable = !host.isServer;
      options = [ "--cmd cd" ];
    };
  };
}
