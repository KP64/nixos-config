{
  den.aspects.kg = { lib, ... }: {
    persistHome = { config, ... }: {
      directories = lib.optional config.programs.anki.enable "${config.xdg.dataHome}/Anki2";
    };

    homeManager =
      { host, config, ... }:
      let
        usernameSecret = "anki/username";
        syncKeySecret = "anki/sync_key";
      in
      lib.optionalAttrs (!host.isServer && host.isGraphical) {
        sops.secrets = {
          ${usernameSecret} = { };
          ${syncKeySecret} = { };
        };

        programs.anki = {
          enable = true;
          style = "anki";
          theme = "followSystem";
          uiScale = 1.0;
          reduceMotion = false;
          minimalistMode = false;

          profiles.${config.home.username} = {
            default = true;
            sync =
              let
                inherit (config.sops) secrets;
              in
              {
                autoSync = true;
                syncMedia = true;
                usernameFile = secrets.${usernameSecret}.path;
                keyFile = secrets.${syncKeySecret}.path;
              };
          };
        };
      };
  };
}
