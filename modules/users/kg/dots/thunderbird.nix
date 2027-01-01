toplevel: {
  den.aspects.kg = { lib, ... }: {
    persistHome = { config, ... }: {
      directories = lib.optional config.programs.thunderbird.enable ".thunderbird";
    };

    # TODO: Add email auth, encryption and signing
    homeManager =
      {
        host,
        user,
        config,
        ...
      }:
      let
        inherit (config.home) username;
        inherit (toplevel.config.lib.flake.util) toFlattenedByDots;
      in
      {
        accounts.email.accounts.${username} = {
          primary = true;
          address = user.email;
          realName = with user; "${firstName} ${lastName}";
          userName = username;
          thunderbird.enable = true;
        };

        catppuccin.thunderbird.profile = username;

        programs.thunderbird = {
          enable = !host.isServer && host.isGraphical;
          profiles.${username} = {
            isDefault = true;
            withExternalGnupg = true;
            search =
              let
                default = "ddg";
              in
              {
                inherit default;
                privateDefault = default;
                force = true;
              };
            settings = toFlattenedByDots {
              extensions.autoDisableScopes = 0;
              general.autoScroll = true;
              privacy.donottrackheader.enabled = true;
              toolkit.telemetry.server = "";
              network.trr.mode = 5; # Off by choice -> Uses system DNS resolver
              mail.e2ee = {
                auto_enable = true;
                auto_disable = true;
              };
            };
          };
        };
      };
  };
}
