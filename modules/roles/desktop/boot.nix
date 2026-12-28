{
  # NOTE: Settings are taken from https://wiki.nixos.org/wiki/Plymouth
  den.default.nixos =
    {
      host,
      config,
      lib,
      pkgs,
      ...
    }:
    lib.optionalAttrs (!host.isServer) {
      fonts.packages = lib.optional (
        config.services.bootvine.enable && config.services.kmscon.enable
      ) pkgs.nerd-fonts.jetbrains-mono;

      # Hide the OS choice for bootloaders.
      # It's still possible to open the bootloader list by pressing any key
      # It will just not appear on screen unless a key is pressed
      boot.loader.timeout = 0;

      services = {
        bootvine.enable = true;

        # NOTE: Changing the palette here affects bootvine too
        kmscon = {
          enable = true;
          useXkbConfig = true;
          config = {
            hwaccel = config.hardware.graphics.enable;
            libseat = true;
            font-name = "JetBrainsMono Nerd Font Mono";
          };
        };
      };
    };
}
