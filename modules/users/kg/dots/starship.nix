{
  den.aspects.kg.homeManager = { host, ... }: {
    programs.starship = {
      enable = !host.isServer;
      presets = [ "bracketed-segments" ];
    };
  };
}
