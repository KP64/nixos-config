{
  config,
  lib,
  inputs,
  ...
}:
let
  inherit (config.lib.flake.network) addressesIn cidrOf staticAddresses;

  netLib = inputs.nix-net-lib.lib;

  # The prefix length of a CIDR range.
  maskOf = cidr: (netLib.decompose cidr).mask;
in
{
  flake-file.inputs.nix-net-lib = {
    type = "github";
    owner = "0xCCF4";
    repo = "nix-net-lib";
    inputs = {
      nixpkgs.follows = "nixpkgs";
      nixpkgs-lib.follows = "nixpkgs";
    };
  };

  nix-lib.lib.network =
    let
      inherit (lib.types)
        attrs
        functionTo
        listOf
        str
        ;
    in
    {
      fromHostPart = {
        type = functionTo (functionTo str);
        description = ''
          Combines a CIDR range with a host part into an address.
          IPv6 host parts as "::201", IPv4 ones as ".1" or "0.0.0.1".
        '';
        fn =
          cidr: hostPart:
          let
            # ".1" is short for "0.0.0.1".
            octets = builtins.filter (o: o != "") (lib.splitString "." hostPart);
            full =
              if lib.hasInfix ":" hostPart then
                hostPart
              else
                builtins.concatStringsSep "." (builtins.genList (_: "0") (4 - builtins.length octets) ++ octets);
            network = netLib.decompose cidr;
            host = netLib.decompose "${full}/${toString network.mask}";
          in
          lib.throwIfNot (builtins.all (p: p == 0) host.networkParts)
            "network: ${hostPart} is not a host part of ${cidr}"
            (
              netLib.canonical (
                (netLib.ip cidr).composeStr (lib.zipListsWith builtins.add network.networkParts
                  host.deviceParts
                ) null
              )
            );
      };

      withPrefix = {
        type = functionTo (functionTo str);
        description = "The address with the prefix length of its topology network's range.";
        fn = network: addr: "${addr}/${toString (maskOf (cidrOf network addr))}";
      };

      cidrOf = {
        type = functionTo (functionTo str);
        description = "The range of a topology network with the same family as the address or host part.";
        fn =
          network: addr:
          let
            family = if lib.hasInfix ":" addr then "cidrv6" else "cidrv4";
          in
          network.${family}
          |> lib.throwIf (network.${family} == null) "network: ${network.id} has no ${family} for ${addr}";
      };

      staticAddresses = {
        type = functionTo (listOf str);
        description = "The addresses of a topology interface, without descriptive labels like DHCP.";
        fn = iface: builtins.filter (addr: netLib.ip' addr != null) iface.addresses;
      };

      addressesIn = {
        type = functionTo (functionTo (functionTo (listOf str)));
        description = "Static addresses of a topology node in a network: topology, network id, node id.";
        fn =
          topology: netId: nodeId:
          topology.nodes.${nodeId}.interfaces or { }
          |> builtins.attrValues
          |> builtins.filter (iface: iface.network == netId)
          |> builtins.concatMap staticAddresses
          |> lib.unique;
      };

      gateways = {
        type = functionTo (functionTo (listOf str));
        description = "Addresses of a topology network's router: topology, network id.";
        fn =
          topology: netId:
          let
            inherit (topology.networks.${netId}) router;
          in
          lib.optionals (router != null) (addressesIn topology netId router);
      };

      ipv6Token = {
        type = functionTo (functionTo str);
        description = "The networkd IPv6 token of a topology interface: its static IPv6 host part, else a stable privacy address.";
        fn =
          topology: iface:
          let
            addr = lib.findFirst netLib.ip6.checkNoMask null (staticAddresses iface);
            inherit (topology.networks.${iface.network}) cidrv6;
          in
          if addr == null then
            "prefixstable"
          else
            "static:${(netLib.decompose "${addr}/${toString (maskOf cidrv6)}").deviceNoMask}";
      };

      dhcpPool = {
        type = functionTo (functionTo attrs);
        description = "networkd DHCP server pool of a topology network, kept below its first static IPv4 address.";
        fn =
          topology: netId:
          let
            # Addresses below this are left to static hosts.
            dhcpPoolOffset = 10;

            inherit (topology.networks.${netId}) cidrv4;
            hostIndex =
              addr:
              builtins.foldl' (acc: p: acc * 256 + p) 0
                (netLib.decompose "${addr}/${toString (maskOf cidrv4)}").deviceParts;
            statics =
              builtins.attrNames topology.nodes
              |> builtins.concatMap (addressesIn topology netId)
              |> builtins.filter netLib.ip4.checkNoMask
              |> map hostIndex
              |> builtins.filter (i: i > dhcpPoolOffset);
          in
          {
            PoolOffset = dhcpPoolOffset;
          }
          // lib.optionalAttrs (statics != [ ]) {
            PoolSize = builtins.foldl' lib.min (builtins.head statics) statics - dhcpPoolOffset;
          };
      };

      addressesOf = {
        type = functionTo (functionTo (listOf str));
        description = "Static addresses of a topology node, IPv6 first.";
        fn =
          nodeId:
          let
            allAddresses =
              config.topology.config.nodes.${nodeId}.interfaces or { }
              |> builtins.attrValues
              |> builtins.concatMap staticAddresses;
          in
          builtins.filter netLib.ip6.checkNoMask allAddresses
          ++ builtins.filter netLib.ip4.checkNoMask allAddresses;
      };
    };
}
