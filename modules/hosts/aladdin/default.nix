{ den, ... }: {
  den = {
    hosts.aladdin = {
      isServer = false;
      isBuilder = true;
      isGamingCapable = true;
      isGraphical = true;

      interfaces.enp9s0 = {
        home = { };
        connectedTo = [ "switch.LAN2" ];
      };

      settings = {
        yubikey.lockOnRemoval = false;
        fs.disk.device = "/dev/disk/by-id/ata-WDC_WDS500G2B0B-00YS70_193513800266";
      };
    };

    aspects.aladdin = {
      includes = with den.aspects; [
        boot._.secure
        catppuccin
        nvidia
        tpm

        fs._.esp
        fs._.luks._.fido
        fs._.btrfs-impermanent
      ];

      nixos = { config, ... }: {
        topology.self.hardware.info = (builtins.head config.hardware.facter.report.hardware.cpu).model_name;

        services.xserver.xkb.layout = "de";
      };
    };
  };
}
