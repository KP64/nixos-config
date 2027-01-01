{ den, lib, ... }:
{
  den.aspects.fs._.luks = {
    includes = [ den.aspects.fs._.disk ];

    settings = {
      name = lib.mkOption {
        type = lib.types.nonEmptyStr;
        default = "cryptroot";
        description = "Name of the opened LUKS device under /dev/mapper.";
      };
      installKey = lib.mkOption {
        type = lib.types.nonEmptyStr;
        default = "/tmp/cryptroot.key";
        description = "Temporary key used only while installing. The unlock mechanism wipes it after enrolling.";
      };
    };

    nixos =
      { host, ... }:
      let
        inherit (host.settings.fs.luks) name installKey;
      in
      {
        disko.devices.disk.${host.name}.content.partitions.root.content = {
          type = "luks";
          inherit name;
          passwordFile = installKey;
          preCreateHook = ''
            # No trailing newline: disko strips it from the passphrase, systemd-cryptenroll would not.
            key=$(openssl rand -hex 32)
            install -m 600 /dev/null ${installKey}
            printf '%s' "''${key}" >${installKey}
          '';
          settings.allowDiscards = true;
        };
      };
  };
}
