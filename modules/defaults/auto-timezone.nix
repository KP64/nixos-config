{ lib, ... }: {
  den.default.nixos =
    { host, config, ... }:
    let
      dirName = "timezone";
      localtime = "/var/lib/${dirName}/localtime";
    in
    lib.optionalAttrs (!host.isServer) {
      security.polkit.enable = true;

      location.provider = "geoclue2";
      services.automatic-timezoned.enable = true;

      # timedated can't replace /etc/localtime on an immutable /etc, so it writes this symlink instead.
      environment.etc.localtime.source = localtime;
      systemd.services.systemd-timedated = {
        environment.SYSTEMD_ETC_LOCALTIME = localtime;
        # Creates the directory and makes it writable under the unit's ProtectSystem=strict.
        serviceConfig.StateDirectory = dirName;
      };

      # geoclue 2.8 needs an [ip] method; the NixOS module doesn't emit one, and iwd gives the wifi source no scans.
      # TODO: Remove this when https://gitlab.freedesktop.org/geoclue/geoclue/-/work_items/162 is closed
      #        -> Consider contributing
      environment.etc."geoclue/conf.d/90-ip.conf" = {
        enable = config.services.geoclue2.enable && config.networking.wireless.iwd.enable;
        text = ''
          [ip]
          enable=true
          method=ichnaea
        '';
      };
    };
}
