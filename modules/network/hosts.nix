toplevel@{ lib, ... }:
{
  den.schema.host.options.interfaces = lib.mkOption {
    default = { };
    example = {
      end0 = {
        home.addresses = [ "::201" ];
        connectedTo = [ "router.LAN2" ];
      };
      wlan0.home = { };
    };
    description = ''
      Interfaces of this host by kernel name. Every attribute besides the options below is the
      network the interface is in, holding the host parts of its static addresses.
    '';
    type =
      let
        inherit (lib) types;
      in
      types.attrsOf (
        types.submodule (
          { config, options, ... }: {
            freeformType = types.attrsOf (
              types.submodule {
                options = {
                  gateway = lib.mkOption {
                    type = types.bool;
                    default = false;
                    description = "Whether this host routes the network through this interface.";
                    example = true;
                  };
                  addresses = lib.mkOption {
                    type = types.listOf types.nonEmptyStr;
                    default = [ ];
                    example = [
                      "::201"
                      ".1"
                    ];
                    description = ''
                      Host parts of the static addresses, combined with the network's prefix.
                      IPv6 as "::201", IPv4 as ".1" or "0.0.0.1". Without any, the interface uses DHCP and SLAAC.
                    '';
                  };
                };
              }
            );
            options = {
              virtual = lib.mkOption {
                type = types.bool;
                default = false;
                description = "Whether this is a virtual interface, e.g. a bridge. Others must be in the facter report.";
                example = true;
              };
              connectedTo = lib.mkOption {
                type = types.listOf (types.strMatching "[^.]+\\..+");
                default = [ ];
                example = [ "router.LAN1" ];
                description = "Topology interfaces this one is cabled to, as <node>.<interface>.";
              };
              networks = lib.mkOption {
                type = types.attrsOf types.raw;
                readOnly = true;
                internal = true;
                default = removeAttrs config (builtins.attrNames options);
                description = "The networks of this interface: every attribute that isn't an option.";
              };
            };
          }
        )
      );
  };

  topology.modules = [
    (
      { config, ... }:
      let
        hosts = toplevel.config.lib.flake.util.hostsWith (_: true);

        # Parsed once per host, the assertions read it again.
        facterInterfaces = lib.genAttrs' hosts (
          host:
          lib.nameValuePair host.name (
            lib.optionalAttrs (host.facter.reportPath != null) (
              let
                inherit (lib.importJSON host.facter.reportPath) hardware;
                # hwinfo gets the class wrong on either the interface or its controller, e.g. on aladdin and mahdi.
                isWifi =
                  name:
                  (hardware.network_interface or [ ]) ++ (hardware.network_controller or [ ])
                  |> builtins.any (
                    entry:
                    builtins.elem name (entry.unix_device_names or [ ])
                    && builtins.elem entry.sub_class.name [
                      "WLAN"
                      "WLAN controller"
                    ]
                  );
              in
              hardware.network_interface or [ ]
              |> builtins.filter (iface: iface.sub_class.name != "Loopback")
              |> (
                ifaces:
                lib.genAttrs' ifaces (
                  iface:
                  let
                    name = builtins.head iface.unix_device_names;
                  in
                  lib.nameValuePair name { type = if isWifi name then "wifi" else "ethernet"; }
                )
              )
            )
          )
        );

        declaredInterfaces =
          host:
          builtins.mapAttrs (
            _: iface:
            let
              inherit (iface) networks;
              netId = builtins.head (builtins.attrNames networks);
            in
            {
              inherit (iface) virtual;
              physicalConnections = map (
                target:
                let
                  # "node.interface"
                  parts = builtins.match "([^.]+)\\.(.+)" target;
                in
                config.lib.topology.mkConnection (builtins.head parts) (builtins.elemAt parts 1)
              ) iface.connectedTo;
            }
            // lib.optionalAttrs (networks != { }) (
              let
                inherit (networks.${netId}) gateway addresses;
              in
              {
                network = netId;
                inherit gateway;
                hostAddresses = addresses;
                # Clients without a static IPv4 ask for one.
                dhcp =
                  config.networks.${netId}.router != host.name
                  && config.networks.${netId}.cidrv4 != null
                  && builtins.all (lib.hasInfix ":") addresses;
              }
            )
          ) host.interfaces;
      in
      {
        nodes = lib.genAttrs' hosts (
          host:
          lib.nameValuePair host.name {
            interfaces = lib.mkMerge [
              facterInterfaces.${host.name}
              (declaredInterfaces host)
            ];
          }
        );

        assertions = builtins.concatMap (
          host:
          host.interfaces
          |> lib.mapAttrsToList (
            id: iface: [
              {
                assertion = builtins.length (builtins.attrNames iface.networks) <= 1;
                message = "topology: ${host.name}'s interface ${id} is in several networks: ${toString (builtins.attrNames iface.networks)}";
              }
              {
                assertion =
                  iface.virtual || host.facter.reportPath == null || facterInterfaces.${host.name} ? ${id};
                message = "topology: ${host.name} has no interface ${id} in its facter report. Set virtual = true if it is virtual.";
              }
            ]
          )
          |> builtins.concatLists
        ) hosts;
      }
    )
  ];
}
