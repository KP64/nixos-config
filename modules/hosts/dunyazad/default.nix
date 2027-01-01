{ den, ... }:
{
  den = {
    hosts.aarch64-linux.dunyazad = {
      isServer = true;
      isBuilder = false;
      isGamingCapable = false;
      isGraphical = false;
      ipv6Token = "212";

      settings = {
        rpi = {
          type = "4";
          model = "B";
        };
        fs = {
          disk.device = "/dev/mmcblk0";
          esp.mountpoint = "/boot/firmware";
        };
      };
    };

    aspects.dunyazad = {
      includes = with den.aspects; [
        rpi
        fs._.esp
        fs._.btrfs-impermanent
      ];
    };
  };
}
