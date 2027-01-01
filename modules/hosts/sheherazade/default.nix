{ den, ... }: {
  den = {
    hosts.aarch64-linux.sheherazade = {
      isServer = true;
      isBuilder = false;
      isGamingCapable = false;
      isGraphical = false;
      ipv6Token = "224";

      settings = {
        rpi.type = "400";
        fs = {
          disk.device = "/dev/mmcblk0";
          esp.mountpoint = "/boot/firmware";
        };
      };
    };

    aspects.sheherazade.includes = with den.aspects; [
      rpi
      fs._.esp
      fs._.btrfs-impermanent
      rtc
    ];
  };
}
