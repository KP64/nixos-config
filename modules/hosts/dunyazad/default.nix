toplevel@{ den, ... }:
{
  # TODO: Remove this and add patch to upstream repo.
  flake-file.inputs.nixos-raspberrypi-no-console = {
    inherit (toplevel.config.flake-file.inputs.nixos-raspberrypi) type repo;
    owner = "KP64";
    inputs = {
      argononed.follows = "nixos-raspberrypi/argononed";
      flake-compat.follows = "nixos-raspberrypi/flake-compat";
      nixos-images.follows = "nixos-raspberrypi/nixos-images";
      nixpkgs.follows = "nixos-raspberrypi/nixpkgs";
    };
  };

  den = {
    hosts.aarch64-linux.dunyazad = {
      isServer = true;
      isBuilder = false;
      isGamingCapable = false;
      isGraphical = false;
      ipv6Token = "212";

      settings.rpi = {
        type = "4";
        model = "B";
        input = "nixos-raspberrypi-no-console";
      };
    };

    aspects.dunyazad = {
      includes = with den.aspects; [
        rpi
        fs._.rpi._.ext4
      ];
    };
  };
}
