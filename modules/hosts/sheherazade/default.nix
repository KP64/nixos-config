{ den, ... }: {
  den = {
    hosts.aarch64-linux.sheherazade = {
      isServer = true;
      isBuilder = false;
      isGamingCapable = false;
      isGraphical = false;
      ipv6Token = "224";

      settings.rpi.type = "400";
    };

    aspects.sheherazade = {
      includes = with den.aspects; [
        rpi
        fs._.rpi._.ext4
        rtc
      ];
    };
  };
}
