{ den, ... }: {
  den.aspects.dunyazad = {
    includes = [ den.aspects.wifi ];

    nixos = { host, ... }: {
      networking.domain = "srvd.space";

      systemd.network.networks."10-wlan0" = {
        name = "wlan0";
        DHCP = "ipv4";
        networkConfig = {
          IPv6AcceptRA = true;
          IPv6PrivacyExtensions = false;
          DNSSEC = true;
          LLMNR = false;
        };
        ipv6AcceptRAConfig.Token = "static:::${host.ipv6Token}";
      };
    };
  };
}
