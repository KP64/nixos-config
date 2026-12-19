{
  den.aspects.sheherazade = {
    nixos = { host, ... }: {
      systemd.network.networks."10-end0" = {
        name = "end0";
        networkConfig = {
          IPv6AcceptRA = true;
          IPv6PrivacyExtensions = false;
        };
        ipv6AcceptRAConfig.Token = "static:::${host.ipv6Token}";
      };
    };
  };
}
