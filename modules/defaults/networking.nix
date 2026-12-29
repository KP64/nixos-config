{
  den.default.nixos = { host, ... }: {
    systemd.network = {
      enable = true;
      wait-online.anyInterface = !host.isServer;
    };

    hardware.facter.detected.dhcp.enable = false;

    networking = {
      useDHCP = false;
      dhcpcd.enable = false;

      firewall = {
        pingLimit = "10/second burst 20 packets";
        checkReversePath = "strict";
        filterForward = true;
      };
      nftables = {
        enable = true;
        flattenRulesetFile = true;
        flushRuleset = true;
      };
    };
  };
}
