{ den, inputs, ... }: {
  den = {
    hosts.aarch64-linux.zarqa = {
      instantiate =
        { modules, ... }:
        inputs.nixos-raspberrypi.lib.nixosSystem {
          inherit modules;
          # Already taken care of
          trustCaches = false;
        };

      isServer = true;
      isConfigBuilder = false;
      isGamingCapable = false;
      isGraphical = false;
      ipv6Token = "201";

      # TODO: Add Cfg
      usbguardCfg = [ ];
    };

    aspects.zarqa = {
      includes = with den.aspects; [
        fs._.rpi._.ext4
        rtc
      ];
      nixos = {
        imports = [ inputs.nixos-raspberrypi.nixosModules.raspberry-pi-3.base ];

        boot.loader.raspberry-pi.bootloader = "kernel";
      };
    };
  };
}
