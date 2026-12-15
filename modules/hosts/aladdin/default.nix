{ den, ... }: {
  den = {
    hosts.aladdin = {
      isServer = false;
      isConfigBuilder = true;
      isGamingCapable = true;
      isGraphical = true;

      settings.yubikey.lockOnRemoval = false;
    };

    aspects.aladdin = {
      includes = with den.aspects; [
        boot._.secure
        catppuccin
        nvidia
        tpm
      ];

      nixos.services.xserver.xkb.layout = "de";
    };
  };
}
