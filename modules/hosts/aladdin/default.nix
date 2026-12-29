{ den, ... }: {
  den = {
    hosts.aladdin = {
      isServer = false;
      isBuilder = true;
      isGamingCapable = true;
      isGraphical = true;

      settings = {
        yubikey.lockOnRemoval = false;
        fs.btrfs-impermanent-fido.device = "/dev/disk/by-id/ata-WDC_WDS500G2B0B-00YS70_193513800266";
      };
    };

    aspects.aladdin = {
      includes = with den.aspects; [
        boot._.secure
        catppuccin
        nvidia
        tpm

        fs._.btrfs-impermanent-fido
      ];

      nixos = { config, ... }: {
        topology.self.hardware.info = (builtins.head config.hardware.facter.report.hardware.cpu).model_name;

        services.xserver.xkb.layout = "de";
      };
    };
  };
}
