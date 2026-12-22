{ den, lib, ... }:
let
  cond = host: (!host.isServer && host.isGraphical && host.isGamingCapable);
in
{
  den.aspects.gaming.provides = {
    to-hosts.nixos =
      { host, pkgs, ... }:
      lib.optionalAttrs (cond host) {
        boot.kernelPackages = pkgs.linuxPackages_zen;
        # NOTE: Locking kernel prevents a controller's kernel module to load. (e.g. hid_playstation)
        security.lockKernelModules = lib.mkForce false;
      };

    steam =
      { host, ... }:
      lib.optionalAttrs (cond host) {
        includes = with den; [
          aspects.gaming
          (batteries.unfree [
            "steam"
            "steam-unwrapped"
          ])
        ];

        # Login, installed games and saves without cloud sync.
        persistHome =
          {
            osConfig ? null,
            config,
            ...
          }:
          {
            directories = lib.optional (osConfig.programs.steam.enable or false) "${config.xdg.dataHome}/Steam";
          };

        provides.to-hosts.nixos = { pkgs, ... }: {
          programs.steam = {
            enable = true;
            extest.enable = true;
            gamescopeSession.enable = true;
            protontricks.enable = true;
            extraCompatPackages = [ pkgs.proton-ge-bin ];
          };
        };
      };

    lutris =
      { host, ... }:
      lib.optionalAttrs (cond host) {
        includes = [ den.aspects.gaming ];

        # Game configurations and the default install location, which has no option.
        persistHome = { config, ... }: {
          directories = lib.optionals config.programs.lutris.enable [
            "${config.xdg.dataHome}/lutris"
            "Games"
          ];
        };

        # https://github.com/lutris/docs/blob/master/HowToEsync.md
        # https://wiki.nixos.org/wiki/Lutris#Using_Esync
        provides.to-hosts.nixos =
          let
            NOFILE = 524288;
          in
          { config, ... }: {
            systemd.settings.Manager.DefaultLimitNOFILE = NOFILE;
            security.pam.loginLimits = [
              {
                domain = "@${config.users.groups.users.name}";
                type = "hard";
                item = "nofile";
                value = NOFILE;
              }
            ];
          };
        homeManager =
          {
            nixosConfig ? null,
            pkgs,
            ...
          }:
          {
            programs.lutris = {
              enable = true;
              defaultWinePackage = pkgs.proton-ge-bin;
              winePackages = [ pkgs.wineWow64Packages.full ];
              protonPackages = [ pkgs.proton-ge-bin ];
              steamPackage = nixosConfig.programs.steam.package or pkgs.steam;
            };
          };
      };
  };
}
