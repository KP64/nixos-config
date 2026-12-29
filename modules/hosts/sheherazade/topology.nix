{
  den.aspects.sheherazade.nixos =
    { config, ... }:
    let
      inherit (config.lib.topology) mkConnection;
    in
    {
      topology.self.interfaces.end0 = {
        physicalConnections = [ (mkConnection "router" "LAN2") ];
        network = "home";
      };
    };
}
