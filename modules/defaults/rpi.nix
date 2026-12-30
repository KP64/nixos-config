toplevel@{ den, inputs, ... }:
let
  cache =
    let
      nix.settings = {
        substituters = [ "https://nixos-raspberrypi.cachix.org" ];

        trusted-public-keys = [
          "nixos-raspberrypi.cachix.org-1:4iMO9LXa8BqhU+Rpg6LQKiGa2lsNh/j2oiYLNOQ5sPI="
        ];
      };
    in
    {
      nixos = { inherit nix; };
      homeManager =
        {
          nixosConfig ? null,
          lib,
          ...
        }:
        lib.mkIf (nixosConfig == null) { inherit nix; };
    };
in
{
  flake-file.inputs.nixos-raspberrypi = {
    type = "github";
    owner = "nvmd";
    repo = "nixos-raspberrypi";
    inputs = {
      flake-compat.follows = "";
      nixpkgs.follows = "nixpkgs";
    };
  };
  den = {
    default.includes = [ ({ host, lib, ... }: lib.optionalAttrs host.isBuilder cache) ];

    schema.host = { config, lib, ... }: {
      instantiate = lib.mkIf (config.hasAspect den.aspects.rpi) (
        { modules, ... }:
        inputs.${config.settings.rpi.input}.lib.nixosSystemFull {
          inherit modules;
          # Already taken care of
          trustCaches = false;
        }
      );
    };

    aspects.rpi =
      { lib, ... }:
      lib.mkMerge [
        cache
        {
          settings = {
            type = lib.mkOption {
              readOnly = true;
              type = lib.types.enum [
                "3"
                "4"
                "400"
              ];
              example = "4";
              description = "Pi model.";
            };
            model = lib.mkOption {
              default = null;
              type = lib.types.nullOr lib.types.nonEmptyStr;
              description = "Raspberry pi extra model info.";
              example = "B+";
            };
            input = lib.mkOption {
              default = "nixos-raspberrypi";
              type = lib.types.nonEmptyStr;
              description = "Flake input providing the board modules and `lib.nixosSystem`.";
              example = "nixos-raspberrypi-no-console";
            };
          };

          nixos =
            { host, ... }:
            let
              inherit (host.settings.rpi) input type model;
              ifModelAvailable = lib.optionalString (model != null);

              boardGeneration = ((lib.genAttrs [ "3" "4" ] lib.id) // { "400" = "4"; }).${type};
            in
            {
              imports = [ inputs.${input}.nixosModules."raspberry-pi-${boardGeneration}".base ];

              topology.self = {
                hardware = {
                  image = toplevel.config.lib.flake.util.getAsset {
                    file = "rpi${type}${
                      ifModelAvailable (model |> lib.toLower |> builtins.replaceStrings [ "+" ] [ "p" ])
                    }.png";
                    type = "topology";
                    sha256 =
                      {
                        "3" = "sha256-M1hSQ67UY5vRbCLJ7AhUdV/V+wkSoiuKDNskTFtDGGs=";
                        "4" = "sha256-j5iz74ZciI00wOIwlR1sOpHnDVhnkDhPCQ/cK8GsxrU=";
                        "400" = "sha256-B9frbraTDwtBlundqLEPbm3X8IjH/i9yk5CQJ8k4kgE=";
                      }
                      .${type};
                  };
                  info = "Raspberry Pi ${type}${ifModelAvailable " Model ${model}"}";
                };
              };

              boot.loader.raspberry-pi.bootloader = "kernel";

              # Little RAM, slow SD card.
              zramSwap.enable = true;

              services.usbguard.allowedDevices = builtins.getAttr type (
                lib.fix (self: {
                  # TODO: Add default usbguard config for rpi 3
                  "3" = [ ];
                  "4" = [
                    {
                      id = "1d6b:0002";
                      serial = "0000:01:00.0";
                      name = "xHCI Host Controller";
                      hash = "WLLK8WnDcOZsmC13ldzWRmahoyPD7Y+TLn1uJ4TB2GU=";
                      parent-hash = "MvRvALwPgwJIPJ4ZsIUCR65FuMV4N8+5Xl/ZylmE9z4=";
                      interfaces = [ "09:00:00" ];
                      connect-type = "";
                    }
                    {
                      id = "1d6b:0003";
                      serial = "0000:01:00.0";
                      name = "xHCI Host Controller";
                      hash = "boAZgaZDmSJy5CZ+Sxb27+UaJ9oJP414lq7qslVjPig=";
                      parent-hash = "MvRvALwPgwJIPJ4ZsIUCR65FuMV4N8+5Xl/ZylmE9z4=";
                      interfaces = [ "09:00:00" ];
                      connect-type = "";
                    }
                    {
                      id = "2109:3431";
                      serial = "";
                      name = "USB2.0 Hub";
                      hash = "/yzg/BjU0j0CTc2DYFSrSSr2JGwmQuhhAhpqcTsXZA4=";
                      parent-hash = "WLLK8WnDcOZsmC13ldzWRmahoyPD7Y+TLn1uJ4TB2GU=";
                      interfaces = [ "09:00:00" ];
                      connect-type = "unknown";
                    }
                  ];
                  "400" = self."4" ++ [
                    {
                      id = "04d9:0007";
                      serial = "";
                      name = "Raspberry Pi Internal Keyboard";
                      hash = "01Nu7+UDcwDcAoBNZaQhjmKNFaqvaCK7d1aqSdZ0krU=";
                      parent-hash = "/yzg/BjU0j0CTc2DYFSrSSr2JGwmQuhhAhpqcTsXZA4=";
                      interfaces = [
                        "03:01:01"
                        "03:00:00"
                      ];
                      connect-type = "unknown";
                    }
                  ];
                })
              );
            };
        }
      ];
  };
}
