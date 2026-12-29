{
  den.default.includes = [
    (
      { host, lib, ... }:
      lib.optionalAttrs (!host.isServer) {
        persistHome = { config, ... }: {
          directories = lib.optionals config.xdg.userDirs.createDirectories (
            with config.xdg.userDirs;
            [
              desktop
              documents
              download
              music
              pictures
              projects
              publicShare
              templates
              videos
            ]
          );
        };

        homeManager.xdg = {
          enable = true;
          userDirs = {
            enable = true;
            createDirectories = true;
          };
        };
      }
    )
    (
      { host, lib, ... }:
      lib.optionalAttrs (!host.isServer && host.isGraphical) {
        nixos = { config, ... }: {
          services.displayManager.sddm = {
            enable = true;
            wayland.enable = true;
          };

          fonts.fontconfig.enable = true;

          environment.pathsToLink =
            let
              portalActivated = config.lib.hm.anyHmUser (hmUserCfg: hmUserCfg.xdg.portal.enable);
            in
            lib.optionals (config.home-manager.useUserPackages && portalActivated) (
              map (d: "/share/${d}") [
                "applications"
                "xdg-desktop-portal"
              ]
            );

          qt.enable = true;
        };

        homeManager = {
          gtk.enable = true;
          qt.enable = true;

          home.pointerCursor.enable = true;

          xdg = {
            autostart.enable = true;
            mime.enable = true;
            mimeApps.enable = true;
          };
        };
      }
    )
  ];
}
