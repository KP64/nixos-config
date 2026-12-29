{
  # TODO: Use nixpkgs module when https://github.com/NixOS/nixpkgs/pull/571920 is merged
  # TODO: Fix renaming issue (revert back to wpa_supplicant?)
  den.aspects.wifi.nixos =
    {
      host,
      config,
      lib,
      ...
    }:
    {
      sops = {
        secrets.wifi-password = {
          sopsFile = ../secrets/home-wifi.yaml;
          key = "password";
        };
        templates =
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
          lib.genAttrs [ network "${network}-5GHz" ] (ssid: {
            path = "/var/lib/iwd/${iwdSSIDFilename ssid}.psk";
            content = ''
              [Security]
              Passphrase=${config.sops.placeholder.wifi-password}

              [Settings]
              AutoConnect=true
              ${lib.optionalString (!host.isServer) "AlwaysRandomizeAddress=true"}
            '';
          });
      };

      # TODO: This may be correct now but may change anytime. Change this.
      topology.self.interfaces.wlan0.network = "home";

      networking.wireless.iwd = {
        enable = true;
        settings = {
          # Let systemd-networkd handle this.
          Network.EnableIPv6 = false;
          General = {
            ManagementFrameProtection = 2;
            AddressRandomization = "network";
          };
        };
      };
    };
}
