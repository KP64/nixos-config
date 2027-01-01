{ den, ... }: {
  den.aspects = {
    secrets._.wifi._.home._.password.nixos.sops.secrets.wifi-password = {
      sopsFile = ./home.bin;
      format = "binary";
    };

    wifi = {
      nixos = {
        # Module's 80-iwd.link forces "keep kernel"; mask it so 99-default.link names wlan devices.
        systemd.network.links."80-iwd".enable = false;

        # TODO: Use nixpkgs module when https://github.com/NixOS/nixpkgs/pull/571920 is merged
        networking.wireless.iwd = {
          enable = true;
          settings = {
            # Keep the kernel/udev-created netdev instead of recreating it.
            DriverQuirks.DefaultInterface = "*";
            General = {
              ManagementFrameProtection = 2;
              AddressRandomization = "network";
            };
          };
        };
      };

      _.home = {
        includes = with den.aspects; [
          wifi
          secrets._.wifi._.home._.password
        ];

        nixos =
          {
            host,
            config,
            lib,
            ...
          }:
          {
            sops.templates =
              let
                network = "FRITZ!Box 4630 QX";

                iwdSSIDFilename =
                  ssid:
                  let
                    chars = lib.stringToCharacters ssid;
                    isUnencoded = builtins.all (c: builtins.match "[A-Za-z0-9 _-]" c != null) chars;
                  in
                  if isUnencoded then
                    ssid
                  else
                    "=${
                      lib.concatMapStrings (
                        c:
                        c
                        |> lib.strings.charToInt
                        |> lib.toHexString
                        |> lib.toLower
                      ) chars
                    }";
              in
              {
                ${network} = {
                  path = "/var/lib/iwd/${iwdSSIDFilename network}.psk";
                  content = ''
                    [Security]
                    Passphrase=${config.sops.placeholder.wifi-password}

                    [Settings]
                    AutoConnect=true
                    ${lib.optionalString (!host.isServer) "AlwaysRandomizeAddress=true"}
                  '';
                };
              };
          };
      };
    };
  };
}
