{ den, ... }: {
  den.aspects.mahdi = {
    includes = [ den.aspects.wifi ];

    nixos =
      let
        addr = "220";
      in
      {
        systemd.network.networks."10-wlan0" = {
          name = "wlan0";
          DHCP = "ipv4";
          networkConfig = {
            IPv6AcceptRA = true;
            IPv6PrivacyExtensions = false;
            DNSSEC = true;
            LLMNR = false;
          };
          ipv6AcceptRAConfig.Token = [ "static:::${addr}" ];
        };
      };
  };
}
