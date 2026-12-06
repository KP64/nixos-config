{ den, ... }:
{
  den.aspects.aladdin = {
    includes = [ den.aspects.wifi ];
    nixos.systemd.network.networks."10-wlan0" = {
      name = "wlan0";
      DHCP = "ipv4";
      networkConfig = {
        DNSSEC = true;
        LLMNR = false;

        IPv6AcceptRA = true;
        IPv6PrivacyExtensions = true;
      };
    };
  };
}
