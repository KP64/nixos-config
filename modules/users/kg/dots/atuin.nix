{
  den.aspects.kg = { lib, ... }: {
    persistHome = { config, ... }: {
      # Shell history and the sync encryption key exist only here.
      directories = lib.optional config.programs.atuin.enable "${config.xdg.dataHome}/atuin";
    };

    homeManager = { host, ... }: {
      programs.atuin = {
        enable = !host.isServer;
        forceOverwriteSettings = true;
        daemon.enable = true;
        settings = {
          invert = true;
          filter_mode_shell_up_key_binding = "directory";
          style = "auto";
          update_check = false;
          enter_accept = true;
        };
      };
    };
  };
}
