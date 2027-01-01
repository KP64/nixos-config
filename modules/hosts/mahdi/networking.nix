{ den, ... }: {
  den.aspects.mahdi = {
    includes = [ den.aspects.wifi._.home ];

    # TODO: Remove wifi card on reinstall.
    nixos = { host, ... }: {
      systemd.network.networks =
        let
          DHCP = "ipv4";
          networkConfig = {
            DNSSEC = true;
            LLMNR = false;

            IPv6AcceptRA = true;
            IPv6PrivacyExtensions = false;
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
              ipv6AcceptRAConfig = {
                inherit RouteMetric;
                Token = [ "prefixstable" ];
              };
            };
          "10-ether" =
            let
              RouteMetric = 100;
            in
            {
              name = "en*";
              inherit DHCP networkConfig;
              dhcpV4Config = { inherit RouteMetric; };
              ipv6AcceptRAConfig = {
                inherit RouteMetric;
                Token = [ "static:::${host.ipv6Token}" ];
              };
            };
        };
    };
  };
}
