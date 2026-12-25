{
  den.aspects.kg = { lib, ... }: {
    persistHome = { config, ... }: {
      directories = lib.optional config.programs.zoxide.enable "${config.xdg.dataHome}/zoxide";
    };

    homeManager = { host, ... }: {
      programs.zoxide = {
        enable = !host.isServer;
        options = [ "--cmd cd" ];
      };
    };
  };
}
