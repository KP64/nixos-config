{
  den.aspects.kg =
    { host, lib, ... }:
    lib.optionalAttrs (!host.isServer && host.isGraphical) {
      persistHome = { config, ... }: { directories = [ "${config.xdg.configHome}/Signal" ]; };

      homeManager = { pkgs, ... }: { home.packages = [ pkgs.signal-desktop ]; };
    };
}
