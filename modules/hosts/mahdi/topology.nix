toplevel: {
  den.aspects.mahdi.nixos =
    { config, ... }:
    let
      inherit (toplevel.config.lib.flake.util) getAsset;
    in
    {
      topology.self = {
        hardware = {
          image = getAsset {
            file = "poweredge-r730.png";
            type = "topology";
            sha256 = "sha256-aS3wAebz8cZrF7Vov3wT/Q69AD/tmrC2EIrrZGimGA0=";
          };
          info = with config.hardware.facter.report.smbios.system; "${manufacturer} ${product}";
        };
        interfaces.wlan0.network = "home";
      };
    };
}
