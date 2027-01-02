toplevel: {
  den.default.nixos =
    {
      host,
      config,
      lib,
      ...
    }:
    let
      topology = toplevel.config.topology.config;
      net = toplevel.config.lib.flake.network;
      netLib = toplevel.inputs.nix-net-lib.lib;

      interfaces = lib.filterAttrs (_: iface: iface.network != null) (
        topology.nodes.${host.name}.interfaces or { }
      );
      withPrefix = iface: net.withPrefix topology.networks.${iface.network};
      hasIPv4 = iface: builtins.any netLib.ip4.checkNoMask (net.staticAddresses iface);

      # A routed network's other interfaces, e.g. an access point, are the host's own business.
      isRouted = iface: topology.networks.${iface.network}.router == host.name;
      routerInterfaces = lib.filterAttrs (
        _: iface: iface.gateway && net.staticAddresses iface != [ ]
      ) interfaces;
      clientInterfaces = lib.filterAttrs (_: iface: !isRouted iface) interfaces;
      wifiClientInterfaces = lib.filterAttrs (
        _: iface: iface.type == "wifi" && topology.networks.${iface.network}.wifi.ssid != null
      ) clientInterfaces;

      # Networks whose WiFi password this host needs.
      wifiNetworks =
        lib.filterAttrs (_: iface: iface.type == "wifi") interfaces
        |> builtins.attrValues
        |> map (iface: iface.network)
        |> builtins.filter (netId: topology.networks.${netId}.wifi.passwordFile != null)
        |> lib.unique;

      clientNetworkConfig = {
        DNSSEC = true;
        LLMNR = false;

        IPv6AcceptRA = true;
        IPv6PrivacyExtensions = !host.isServer;
      };

      clientBase =
        { RouteMetric, Token }:
        {
          networkConfig = clientNetworkConfig;
          ipv6AcceptRAConfig = {
            inherit RouteMetric;
            Token = [ Token ];
          };
        };
      dhcpClient =
        args:
        clientBase args
        // {
          DHCP = "ipv4";
          dhcpV4Config = { inherit (args) RouteMetric; };
        };

      clientNetwork =
        id: iface:
        let
          args = {
            RouteMetric = if iface.type == "wifi" then 600 else 100;
            Token = net.ipv6Token topology iface;
          };
        in
        {
          name = id;
        }
        // (
          if iface.dhcp then
            dhcpClient args
          else
            clientBase args
            // {
              DHCP = "no";
              address = map (withPrefix iface) (
                builtins.filter netLib.ip4.checkNoMask (net.staticAddresses iface)
              );
              routes =
                net.gateways topology iface.network
                |> builtins.filter netLib.ip4.checkNoMask
                |> map (Gateway: {
                  inherit Gateway;
                  Metric = args.RouteMetric;
                });
              inherit (topology.networks.${iface.network}) dns;
            }
        );

      routerNetwork =
        id: iface:
        let
          network = topology.networks.${iface.network};
          addrs = net.staticAddresses iface;
        in
        {
          name = id;
          address = map (withPrefix iface) addrs;
          networkConfig = {
            ConfigureWithoutCarrier = true;
            IPv6AcceptRA = false;
            DHCPServer = hasIPv4 iface;
            DHCPPrefixDelegation = true;
            IPv6SendRA = true;
          };
          dhcpServerConfig = net.dhcpPool topology iface.network // {
            DNS = builtins.filter netLib.ip4.checkNoMask network.dns;
          };
          dhcpPrefixDelegationConfig = {
            Announce = true;
            Token = [ (net.ipv6Token topology iface) ];
          };
          ipv6SendRAConfig.DNS = builtins.filter netLib.ip6.checkNoMask network.dns;
          ipv6Prefixes = lib.optional (network.cidrv6 != null) { Prefix = network.cidrv6; };
          # The router is online with its uplink, clients come and go.
          linkConfig.RequiredForOnline = "no";
        };
    in
    {
      systemd.network = {
        enable = true;
        wait-online.anyInterface = !host.isServer;

        networks =
          lib.mapAttrs' (id: iface: lib.nameValuePair "10-${id}" (clientNetwork id iface)) clientInterfaces
          // lib.mapAttrs' (id: iface: lib.nameValuePair "40-${id}" (routerNetwork id iface)) routerInterfaces
          // {
            # Ethernet ports missing from the topology, e.g. uncabled ones.
            "99-ether" =
              dhcpClient {
                RouteMetric = 100;
                Token = "prefixstable";
              }
              // {
                matchConfig.Type = "ether";
                linkConfig.RequiredForOnline = "no";
              };
          };

        # Module's 80-iwd.link forces "keep kernel"; mask it so 99-default.link names wlan devices.
        links = lib.mkIf config.networking.wireless.iwd.enable { "80-iwd".enable = false; };
      };

      hardware.facter.detected.dhcp.enable = false;

      sops = {
        secrets = lib.genAttrs' wifiNetworks (
          netId:
          lib.nameValuePair "wifi/${netId}" {
            sopsFile = topology.networks.${netId}.wifi.passwordFile;
            format = "binary";
          }
        );

        templates =
          let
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
          wifiClientInterfaces
          |> builtins.attrValues
          |> map (iface: iface.network)
          |> lib.unique
          |> (
            netIds:
            lib.genAttrs' netIds (
              netId:
              let
                inherit (topology.networks.${netId}.wifi) ssid;
              in
              lib.nameValuePair ssid {
                path = "/var/lib/iwd/${iwdSSIDFilename ssid}.psk";
                content = ''
                  [Security]
                  Passphrase=${config.sops.placeholder."wifi/${netId}"}

                  [Settings]
                  AutoConnect=true
                  ${lib.optionalString (!host.isServer) "AlwaysRandomizeAddress=true"}
                '';
              }
            )
          );
      };

      networking = {
        useDHCP = false;
        dhcpcd.enable = false;

        # TODO: Use nixpkgs module when https://github.com/NixOS/nixpkgs/pull/571920 is merged
        wireless.iwd = lib.mkIf (wifiClientInterfaces != { }) {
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

        nat = lib.mkIf (routerInterfaces != { }) {
          enable = true;
          internalInterfaces = builtins.attrNames routerInterfaces;
        };

        firewall = {
          interfaces = builtins.mapAttrs (
            _: iface:
            let
              DHCPPort = 67;
            in
            {
              allowedUDPPorts = lib.optional (hasIPv4 iface) DHCPPort;
            }
          ) routerInterfaces;

          pingLimit = "10/second burst 20 packets";
          checkReversePath = "strict";
          filterForward = true;
        };
        nftables = {
          enable = true;
          flattenRulesetFile = true;
          flushRuleset = true;
        };
      };
    };
}
