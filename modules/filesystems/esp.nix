{ den, lib, ... }: {
  den.aspects.fs._.esp = {
    includes = [ den.aspects.fs._.disk ];

    settings = {
      mountpoint = lib.mkOption {
        type = lib.types.nonEmptyStr;
        default = "/boot";
        description = "Mount point of the ESP.";
        example = "/boot/firmware";
      };
      size = lib.mkOption {
        type = lib.types.nonEmptyStr;
        default = "1G";
        description = "Size of the ESP.";
      };
    };

    nixos = { host, ... }: {
      disko.devices.disk.${host.name}.content.partitions.ESP = {
        priority = 1;
        inherit (host.settings.fs.esp) size;
        type = "EF00";
        content = {
          type = "filesystem";
          format = "vfat";
          inherit (host.settings.fs.esp) mountpoint;
          mountOptions = [ "umask=0077" ];
        };
      };
    };
  };
}
