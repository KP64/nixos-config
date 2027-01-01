{ den, ... }: {
  den = {
    hosts.aarch64-linux.zarqa = {
      isServer = true;
      isBuilder = false;
      isGamingCapable = false;
      isGraphical = false;
      ipv6Token = "201";

      settings = {
        rpi = {
          type = "3";
          model = "B+";
        };
        fs = {
          disk.device = "/dev/mmcblk0";
          esp.mountpoint = "/boot/firmware";
        };
      };
    };

    aspects.zarqa.includes = with den.aspects; [
      rpi
      fs._.esp
      fs._.btrfs-impermanent
      rtc
    ];
  };
}
