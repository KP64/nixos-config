{ lib, ... }:
{
  den.aspects.fs._.disk = {
    settings.device = lib.mkOption {
      type = lib.types.nonEmptyStr;
      description = "Disk holding the system.";
      example = "/dev/disk/by-id/ata-SAMSUNG_SSD_123";
    };

    nixos = { host, ... }: {
      disko.devices.disk.${host.name} = {
        type = "disk";
        inherit (host.settings.fs.disk) device;
        content.type = "gpt";
      };
    };
  };
}
