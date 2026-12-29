{ den, ... }:
{
  den.aspects.aladdin = {
    includes = [ den.aspects.wifi ];
    nixos = {
      topology.self.interfaces.wlan.network = "home";
      systemd.network.networks =
        let
          DHCP = "ipv4";
          Token = [ "prefixstable" ];
          networkConfig = {
            DNSSEC = true;
            LLMNR = false;

            IPv6AcceptRA = true;
            IPv6PrivacyExtensions = true;
          };
        in
        {
          "10-wlan" =
            let
              RouteMetric = 600;
            in
            {
              matchConfig.Type = "wlan";
              inherit DHCP networkConfig;
              dhcpV4Config = { inherit RouteMetric; };
              ipv6AcceptRAConfig = { inherit RouteMetric Token; };
            };
          "10-ether" =
            let
              RouteMetric = 100;
            in
            {
              name = "en*";
              inherit DHCP networkConfig;
              dhcpV4Config = { inherit RouteMetric; };
              ipv6AcceptRAConfig = { inherit RouteMetric Token; };
            };
        };
    };
  };
}
