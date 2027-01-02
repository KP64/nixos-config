toplevel@{ inputs, ... }:
let
  uplink = "end0";
  wan = "ppp0";
  lan = "br-lan";
  wlan = "wlan0";
in
{
  den = {
    hosts.sheherazade.interfaces = {
      ${uplink}.connectedTo = [ "modem.P1" ];
      ${wan}.virtual = true;
      ${lan} = {
        virtual = true;
        iot = {
          addresses = [ ".1" ];
          gateway = true;
        };
      };
      ${wlan}.iot = { };
    };

    aspects.sheherazade = {
      # DHCP server leases.
      persist.directories = [ "/var/lib/systemd/network" ];

      # TODO: Refactor and complete.
      nixos =
        { config, lib, ... }:
        let
          inherit (toplevel.config.topology.config.networks) iot;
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
            nat.externalInterface = wan;

            firewall.interfaces.${lan}.allowedTCPPorts = config.services.openssh.ports;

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
                  inherit (iot.wifi) ssid;
                  authentication = {
                    mode = "wpa2-sha1";
                    wpaPasswordFile = config.sops.secrets."wifi/iot".path;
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
                    inherit (iot) dns;
                    dhcpV6Config = {
                      PrefixDelegationHint = "::/56";
                      # Telekom's RA doesn't always set the managed flag.
                      WithoutRA = "solicit";
                      inherit UseDNS;
                    };
                    ipv6AcceptRAConfig = { inherit UseDNS; };
                  };

                "30-${lan}-ether" = {
                  name = "!${uplink}";
                  matchConfig.Type = "ether";
                  bridge = [ lan ];
                  linkConfig.RequiredForOnline = "enslaved";
                };

                # The rest comes from the topology.
                "40-${lan}".dhcpPrefixDelegationConfig.UplinkInterface = wan;
              };
            };
          };
        };
    };
  };
}
