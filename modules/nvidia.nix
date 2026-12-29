{ den, ... }:
let
  nixpkgs.config.cudaSupport = true;

  nix.settings = {
    substituters = [ "https://cache.nixos-cuda.org" ];
    trusted-public-keys = [ "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M=" ];
  };
in
{
  den = {
    default = {
      os =
        {
          host,
          config,
          lib,
          ...
        }:
        lib.mkIf (host.isBuilder || config.nixpkgs.confdig.cudaSupport or false) { inherit nix; };
      homeManager =
        {
          lib,
          osConfig ? null,
          config,
          ...
        }:
        lib.mkIf (osConfig == null && config.nixpkgs.config.cudaSupport or false) { inherit nix; };
    };

    aspects.nvidia = {
      includes = [
        (den.batteries.unfree [
          "nvidia-x11"
          "nvidia-settings"
        ])
      ];

      homeManager =
        {
          lib,
          osConfig ? null,
          ...
        }:
        lib.mkIf (osConfig == null) { inherit nixpkgs; };

      os = { inherit nixpkgs; };
      nixos = {
        services.xserver.videoDrivers = [ "nvidia" ];

        hardware = {
          nvidia = {
            open = true;
            nvidiaPersistenced = true;
            powerManagement.enable = true;
            prime.allowExternalGpu = true;
          };
          nvidia-container-toolkit.enable = true;
        };
      };
    };
  };
}
