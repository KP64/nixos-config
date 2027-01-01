{ inputs, den, ... }: {
  den.aspects.sheherazade = {
    # DHCP server leases.
    persist.directories = [ "/var/lib/systemd/network" ];

    includes = [ den.aspects.secrets._.wifi._.home._.password ];

    # TODO: Refactor and complete.
    nixos =
      {
        host,
        config,
        lib,
        ...
      }:
      let
        uplink = "end0";
        wan = "ppp0";
        lan = "br-lan";
        wlan = "wlan0";
        dns = {
          v4 = [
            "9.9.9.9"
            "149.112.112.112"
          ];
          v6 = [
            "2620:fe::fe"
            "2620:fe::9"
          ];
        };
      in
      {
        imports = [ inputs.nixos-raspberrypi.nixosModules.raspberry-pi-4.wireless ];
        hardware.raspberry-pi.wireless.brcmfmac-options.enable = true;

        boot.kernelModules = [ "pppoe" ];

        sops = {
          secrets = lib.genAttrs' [ "username" "password" ] (
            s: lib.nameValuePair "pppoe/${s}" { sopsFile = ./secrets.yaml; }
          );
          templates.pppoe.content = ''
            user "${config.sops.placeholder."pppoe/username"}"
            password "${config.sops.placeholder."pppoe/password"}"
          '';
        };

        networking = {
          nat = {
            enable = true;
            externalInterface = wan;
            internalInterfaces = [ lan ];
          };

          firewall.interfaces.${lan} =
            let
              DHCPPort = 67;
            in
            {
              allowedTCPPorts = config.services.openssh.ports;
              allowedUDPPorts = [ DHCPPort ];
            };

          # PPPoE lowers the MTU to 1492: clamp the MSS, so TCP never stalls on a PMTU black hole.
          nftables.tables.mss-clamp = {
            family = "inet";
            content = ''
              chain forward {
                type filter hook forward priority mangle; policy accept;
                oifname "${wan}" tcp flags syn / syn,rst tcp option maxseg size set rt mtu
              }
            '';
          };
        };

        services = {
          usbguard.allowedDevices = [
            {
              id = "0bda:8153";
              serial = "9CEBE8B03F5A";
              name = "USB 10/100/1000 LAN";
              hash = "1Yj0BxgFrSzkNzNnNHpEzhZkDWykjpAhw+DLUBQgPyE=";
              parent-hash = "boAZgaZDmSJy5CZ+Sxb27+UaJ9oJP414lq7qslVjPig=";
              interfaces = [
                "ff:ff:00"
                "02:06:00"
                "0a:00:00"
                "0a:00:00"
              ];
              connect-type = "unknown";
            }
          ];

          # SSH from the LAN only, never from the internet.
          openssh.openFirewall = lib.mkForce false;

          pppd = {
            enable = true;
            peers.telekom.config = ''
              plugin pppoe.so
              nic-${uplink}
              ifname ${wan}
              file ${config.sops.templates.pppoe.path}
              hide-password
              noauth
              +ipv6
              noipdefault
              # Added on IPCP up, so it never races the IPv4 address.
              defaultroute
              persist
              maxfail 0
              holdoff 5
              lcp-echo-interval 15
              lcp-echo-failure 4
              mtu 1492
              mru 1492
            '';
          };

          hostapd = {
            enable = true;
            radios.${wlan} = {
              band = "2g";
              countryCode = "DE";
              networks.${wlan} = {
                ssid = "RPI2.4-GHz";
                authentication = {
                  mode = "wpa2-sha1";
                  wpaPasswordFile = config.sops.secrets.wifi-password.path;
                };
                # hostapd enslaves wlan0 itself, networkd can't while it's an AP.
                settings.bridge = lan;
              };
            };
          };
        };

        systemd = {
          services.pppd-telekom =
            let
              # The pppoe plugin only takes nic-<if> if the interface already exists, else "Unrecognized option".
              bindsTo = [ "sys-subsystem-net-devices-${uplink}.device" ];
            in
            {
              inherit bindsTo;
              after = bindsTo;
            };

          network = {
            config.networkConfig.IPv6Forwarding = true;

            netdevs."10-${lan}".netdevConfig = {
              Kind = "bridge";
              Name = lan;
            };

            networks = {
              # Carrier only: the addresses come over PPPoE.
              "10-${uplink}" = {
                name = uplink;
                networkConfig.LinkLocalAddressing = "no";
                linkConfig.RequiredForOnline = "carrier";
              };

              "20-${wan}" =
                let
                  UseDNS = false;
                in
                {
                  name = wan;
                  networkConfig = {
                    # pppd owns the IPv4 address and default route, networkd IPv6.
                    KeepConfiguration = "static";
                    DHCP = "ipv6";
                    IPv6AcceptRA = true;
                  };
                  dns = dns |> builtins.attrValues |> builtins.concatLists;
                  dhcpV6Config = {
                    PrefixDelegationHint = "::/56";
                    # Telekom's RA doesn't always set the managed flag.
                    WithoutRA = "solicit";
                    inherit UseDNS;
                  };
                  ipv6AcceptRAConfig = { inherit UseDNS; };
                };

              "30-${lan}-ether" = {
                matchConfig = {
                  Type = "ether";
                  Name = "!${uplink}";
                };
                bridge = [ lan ];
                linkConfig.RequiredForOnline = "enslaved";
              };

              "40-${lan}" = {
                name = lan;
                address = [ "192.168.178.1/24" ];
                networkConfig = {
                  ConfigureWithoutCarrier = true;
                  IPv6AcceptRA = false;
                  DHCPServer = true;
                  DHCPPrefixDelegation = true;
                  IPv6SendRA = true;
                };
                dhcpServerConfig =
                  let
                    PoolOffset = 10;
                  in
                  {
                    inherit PoolOffset;
                    PoolSize = 253 - PoolOffset;
                    DNS = dns.v4;
                  };
                dhcpPrefixDelegationConfig = {
                  UplinkInterface = wan;
                  SubnetId = 0;
                  Announce = true;
                  Token = [ "static:::${host.ipv6Token}" ];
                };
                ipv6SendRAConfig.DNS = dns.v6;
                # The router is online with the WAN, LAN clients come and go.
                linkConfig.RequiredForOnline = "no";
              };
            };
          };
        };
      };
  };
}
