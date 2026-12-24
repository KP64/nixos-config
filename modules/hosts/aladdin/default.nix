{ den, ... }: {
  den = {
    hosts.aladdin = {
      isServer = false;
      isConfigBuilder = true;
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

      nixos.services.xserver.xkb.layout = "de";
    };
  };
}
