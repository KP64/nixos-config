{
  den.aspects.kg.homeManager = { config, lib, ... }: {
    programs.zellij = {
      enable = true;
      enableBashIntegration = config.programs.bash.enable;
      enableFishIntegration = config.programs.fish.enable;
      enableZshIntegration = config.programs.zsh.enable;

      attachExistingSession = true;
      exitShellOnExit = true;
      settings = {
        default_shell = lib.mkIf config.programs.nushell.enable "nu";
        show_startup_tips = false;
        show_release_notes = false;
        on_quit = "ask_detach";
        ui.pane_frames.rounded_corners = true;
      };
    };
  };
}
