{
  den.aspects.kg = { lib, ... }: {
    persistHome = { config, ... }: {
      directories = lib.optional config.programs.direnv.enable "${config.xdg.dataHome}/direnv";
    };

    homeManager = { host, ... }: {
      programs.direnv = {
        enable = !host.isServer;
        silent = true;
      };
    };
  };
}
