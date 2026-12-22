{ lib, ... }:
{
  # Shell history and the sync encryption key exist only here.
  den.aspects.kg.persistHome = { config, ... }: {
    directories = lib.optional config.programs.atuin.enable "${config.xdg.dataHome}/atuin";
  };

  den.aspects.kg.homeManager = {
    programs.atuin = {
      enable = true;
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
}
