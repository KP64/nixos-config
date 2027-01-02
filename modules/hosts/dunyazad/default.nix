{ den, ... }:
{
  den = {
    hosts.aarch64-linux.dunyazad = {
      isServer = true;
      isBuilder = false;
      isGamingCapable = false;
      isGraphical = false;

      interfaces.end0 = {
        home.addresses = [ "::212" ];
        connectedTo = [ "switch.LAN5" ];
      };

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
