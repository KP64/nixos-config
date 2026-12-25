toplevel@{ self, ... }:
{
  den.aspects.kg = { lib, ... }: {
    persistHome = { config, ... }: {
      # Marker that the first-run welcome wizard was completed.
      files = lib.optional config.programs.noctalia.enable "${config.xdg.stateHome}/noctalia/.setup-complete";
    };

    homeManager =
      {
        nixosConfig ? null,
        config,
        ...
      }:
      let
        inherit (toplevel.config.lib.flake.util) getAsset;
      in
      {
        programs.noctalia = {
          inherit (config.wayland.windowManager.niri) enable;
          systemd.enable = true;
          settings = {
            config_version = 12;
            bar = {
              default = {
                capsule = true;
                font_weight = 400;
                margin_ends = 10;
                position = "left";
              };
            };
            desktop_widgets.enabled = false;
            idle = {
              behavior = {
                lock = {
                  action = "lock";
                  enabled = nixosConfig != null;
                  timeout = 600;
                };
                lock-and-suspend = {
                  action = "lock_and_suspend";
                  enabled = nixosConfig != null;
                  timeout = 900;
                };
                screen-off = {
                  action = "screen_off";
                  enabled = true;
                  timeout = 660;
                };
              };
              behavior_order = [
                "lock"
                "screen-off"
                "lock-and-suspend"
              ];
            };
            location.auto_locate = true;
            lockscreen.allow_empty_password = true;
            lockscreen_widgets.enabled = false;
            notification.layer = "overlay";
            osd = {
              orientation = "vertical";
              position_vertical = "center_right";
            };
            shell = {
              avatar_path = builtins.path {
                name = "profile-pic";
                path = "${self}/modules/users/${config.home.username}/pfp.jpg";
                recursive = false;
                sha256 = "sha256-Ah71B03bSn7MeHt/weKxp6aKoXxSre/ncXsCJ4MzLfg=";
              };
              launch_apps_as_systemd_services = true;
              offline_mode = false;
              panel = {
                open_near_click_control_center = true;
                open_near_click_session = true;
                open_near_click_wallpaper = true;
              };
              password_style = "random";
            };
            theme = {
              builtin = "Catppuccin";
              community_palette = "Catppuccin Lavender";
              source = "community";
            };
            wallpaper = {
              enabled = true;
              default.path = getAsset {
                file = "leaves.png";
                type = "wallpapers/catppuccin";
                sha256 = "sha256-eYs2/+JsFYfWifynLpU/cty1tXqs4YlXTaRGNbkHBb4=";
              };
              directory = builtins.path {
                name = "Wallpapers";
                path = "${self}/assets/wallpapers";
                sha256 = "sha256-3FvYiYaD1jOV4K3WNwePGbRvUG4Ez8lpS894A7c7vH4=";
              };
            };
          };
        };
      };
  };
}
