{ lib, ... }:
{
  den.default = {
    persist = { config, ... }: {
      directories = lib.optional (
        (config.services.journald.settings.Journal.Storage or null) != "volatile"
      ) "/var/log/journal";
    };

    nixos =
      { host, ... }:
      lib.optionalAttrs (!host.isServer) {
        systemd.coredump.enable = false;
        services.journald.settings.Journal.Storage = "volatile";
      };
  };
}
