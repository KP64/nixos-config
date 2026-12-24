{
  den.aspects.kg = { host, ... }: {
    homeManager.programs.starship = {
      enable = !host.isServer;
      presets = [ "bracketed-segments" ];
    };
  };
}
