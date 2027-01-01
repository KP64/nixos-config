{ inputs, ... }:
{
  # TODO: Switch back to nix-community once both PRs (#333 & #334) are merged.
  flake-file.inputs.impermanence = {
    type = "github";
    owner = "Pablito2020";
    repo = "impermanence";
    inputs = {
      nixpkgs.follows = "nixpkgs";
      home-manager.follows = "";
    };
  };

  den =
    { lib, ... }:
    let
      genPersistOpts = lib.genAttrs [
        "files"
        "directories"
      ];
    in
    {
      attributes =
        let
          impermanentType = lib.types.submodule {
            options = genPersistOpts (
              _:
              (lib.mkOption {
                default = [ ];
                type = lib.types.listOf lib.types.nonEmptyStr;
              })
            );
          };
        in
        {
          persist = {
            type = impermanentType;
            description = "System paths to keep.";
          };
          persistHome = {
            type = impermanentType;
            description = "User paths to keep, relative to the home directory or absolute under it.";
          };
        };

      aspects.impermanence = {
        settings.path = lib.mkOption {
          type = lib.types.nonEmptyStr;
          default = "/persist";
          description = "Mount point of the persistent storage.";
        };

        # Persistent=true timers (e.g. the monthly btrfs scrub) only catch up on missed runs with their stamps.
        persist.directories = [ "/var/lib/systemd/timers" ];

        nixos =
          { host, persist, ... }:
          let
            persistPath = host.settings.impermanence.path;
          in
          {
            imports = [ inputs.impermanence.nixosModules.default ];

            fileSystems.${persistPath}.neededForBoot = true;
            environment.persistence.${persistPath} = {
              hideMounts = true;
            }
            // genPersistOpts (kind: lib.unique (builtins.concatMap (entry: entry.${kind}) persist));
          };

        provides.to-users.homeManager =
          {
            host,
            config,
            persistHome,
            ...
          }:
          {
            home.persistence.${host.settings.impermanence.path} = genPersistOpts (
              kind:
              persistHome
              |> builtins.concatMap (entry: entry.${kind})
              |> map (lib.removePrefix "${config.home.homeDirectory}/")
              |> lib.unique
            );
          };
      };
    };
}
