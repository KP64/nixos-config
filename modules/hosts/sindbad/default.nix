toplevel: {
  den.hosts.x86_64-linux.sindbad = {
    class = "external";

    isServer = false;
    isBuilder = false;
    isGamingCapable = false;
    isGraphical = true;
  };

  perSystem.topology.modules =
    let
      inherit (toplevel.config.lib.flake.util) getAsset;
    in
    [
      {
        nodes.sindbad = {
          deviceType = "device";
          deviceIcon = getAsset {
            file = "arch.svg";
            type = "topology";
            sha256 = "sha256-76ibPfvW5G18NMH3WFV6yoDzgSV89XpIb9seMabt0BY=";
          };
          interfaces.wifi.network = "home";
          hardware = {
            info = "Lenovo Yoga 370";
            image = getAsset {
              file = "lenovo-yoga-370.png";
              type = "topology";
              sha256 = "sha256-uboIdVKu4VvF1rcClUG3awJrZTjIihZ0gJTwC6N5yKs=";
            };
          };
        };
      }
    ];

}
