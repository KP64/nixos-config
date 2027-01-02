toplevel: {
  topology.modules = [
    (
      { config, lib, ... }:
      let
        topologyLib = config.lib.topology;
        inherit (toplevel.config.lib.flake.util) getAsset;

        genLANs = builtins.genList (i: "LAN${toString (i + 1)}");
      in
      {
        networks = {
          home = {
            name = "Home Network";
            cidrv4 = "192.168.178.0/24";
            cidrv6 = "fd34:683f:dc06::/64";
            wifi = {
              ssid = "FRITZ!Box 4630 QX";
              passwordFile = ./home.bin;
            };
          };

          iot = {
            name = "IoT Network";
            cidrv4 = "192.168.179.0/24";
            dns = [
              "9.9.9.9"
              "149.112.112.112"
              "2620:fe::fe"
              "2620:fe::9"
            ];
            wifi = {
              ssid = "RPI2.4-GHz";
              passwordFile = ./home.bin;
            };
          };
        };

        nodes = {
          internet = topologyLib.mkInternet { };
          modem = {
            name = "DSL-Modem";
            deviceType = "device";
            interfaces = {
              DSL.physicalConnections = [ (topologyLib.mkConnection "internet" "*") ];
            }
            // (lib.genAttrs (builtins.genList (i: "P${toString (i + 1)}") 3) (_: { }));
            hardware = {
              info = "DreyTek Vigor167";
              image = getAsset {
                file = "vigor167.png";
                type = "topology";
                sha256 = "sha256-XaP99vGadXkLyXhVEkBm6bkn3o8Zux1ht2m3CQA5q1Y=";
              };
            };
          };
          # TODO: Add more information.
          switch = topologyLib.mkSwitch "Switch" {
            interfaceGroups = [ (genLANs 8) ];
            connections.LAN1 = topologyLib.mkConnection "router" "LAN1";
          };
          router =
            let
              interfaces = genLANs 3;
            in
            topologyLib.mkRouter "Router" {
              info = "Fritz!Box 4630";
              image = getAsset {
                file = "fritzbox4630.png";
                type = "topology";
                sha256 = "sha256-um6RhXg6JJEztd17p6YLwGPxPXJkllvpq/SKD9im5WM=";
              };
              interfaceGroups = [
                [ "WAN" ]
                interfaces
              ];
              connections.WAN = topologyLib.mkConnection "modem" "P2";
              interfaces = lib.genAttrs interfaces (_: {
                network = "home";
                hostAddresses = [ ".1" ];
              });
            };
        };
      }
    )
  ];
}
