{ lib, ... }:
{
  den.default = {
    persist = { config, ... }: {
      directories = lib.optional (
        (config.services.journald.settings.Journal.Storage or null) != "volatile"
      ) "/var/log/journal";
    };

    nixos = { host, ... }: {
      systemd.coredump.enable = host.isServer;
      services.journald.settings.Journal.Storage = lib.mkIf (!host.isServer) "volatile";
    };
  };
}
