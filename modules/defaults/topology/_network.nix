# Topology module: extends networks and interfaces with what hosts need to configure themselves.
# Takes the network library, lib.flake.network.
network:
{ config, lib, ... }:
let
  topology = config;
in
{
  options = {
    networks = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule (
          { name, ... }:
          {
            options = {
              router = lib.mkOption {
                type = with lib.types; nullOr str;
                default =
                  builtins.attrNames topology.nodes
                  |> lib.findSingle (
                    nodeId:
                    builtins.any (iface: iface.gateway && iface.network == name) (
                      builtins.attrValues topology.nodes.${nodeId}.interfaces
                    )
                  ) null (throw "topology: network ${name} has several gateways");
                defaultText = "The node with a gateway interface in this network.";
                description = ''
                  Id of the node that routes this network. Its addresses in the network are the gateways.
                  A NixOS router serves DHCP and router advertisements on its interface holding the address.
                '';
              };

              dns = lib.mkOption {
                type = with lib.types; listOf str;
                default = network.gateways topology name;
                defaultText = "The router's addresses in this network.";
                description = "Nameservers of this network.";
              };

              wifi = {
                ssid = lib.mkOption {
                  type = with lib.types; nullOr str;
                  default = null;
                  description = "SSID of this network. Hosts with a wifi interface in this network connect to it.";
                };
                passwordFile = lib.mkOption {
                  type = with lib.types; nullOr path;
                  default = null;
                  description = "sops encrypted binary file holding the passphrase.";
                };
              };
            };
          }
        )
      );
    };

    nodes = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule (
          { config, ... }:
          let
            node = config;
          in
          {
            # Only NixOS hosts are left without a device type, and their NixOS module sets it to nixos anyway.
            config.deviceType = lib.mkOptionDefault "nixos";

            options.interfaces = lib.mkOption {
              type = lib.types.attrsOf (
                lib.types.submodule (
                  { config, ... }:
                  {
                    options = {
                      hostAddresses = lib.mkOption {
                        type = with lib.types; listOf nonEmptyStr;
                        default = [ ];
                        example = [
                          "::201"
                          ".1"
                        ];
                        description = ''
                          Host parts of static addresses, combined with the prefix of the interface's network
                          into addresses. IPv6 as "::201", IPv4 as ".1" or "0.0.0.1".
                        '';
                      };
                      gateway = lib.mkOption {
                        type = lib.types.bool;
                        default = node.deviceType == "router";
                        defaultText = "Whether the node is a router.";
                        description = "Whether this interface routes its network, which makes its node the network's router.";
                      };
                      dhcp = lib.mkOption {
                        type = lib.types.bool;
                        default = false;
                        description = "Whether this interface gets its IPv4 address over DHCP. Shown as a DHCP address.";
                      };
                    };

                    config.addresses =
                      map (
                        hostPart:
                        network.fromHostPart (network.cidrOf
                          topology.networks.${
                            lib.throwIf (
                              config.network == null
                            ) "topology: ${node.id}.${config.id} has host addresses but no network" config.network
                          }
                          hostPart
                        ) hostPart
                      ) config.hostAddresses
                      ++ lib.optional config.dhcp "DHCP";
                  }
                )
              );
            };
          }
        )
      );
    };
  };
}
