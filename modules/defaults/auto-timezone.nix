{
  den.default.nixos =
    {
      host,
      config,
      lib,
      ...
    }:
    lib.optionalAttrs (!host.isServer) {
      security.polkit.enable = true;

      location.provider = "geoclue2";
      services.automatic-timezoned.enable = true;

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
