{ den, ... }: {
  den = {
    hosts.aarch64-linux.zarqa = {
      isServer = true;
      isBuilder = false;
      isGamingCapable = false;
      isGraphical = false;
      ipv6Token = "201";

      settings.rpi = {
        type = "3";
        model = "B+";
      };
    };

    aspects.zarqa.includes = with den.aspects; [
      rpi
      fs._.rpi._.ext4
      rtc
    ];
  };
}
