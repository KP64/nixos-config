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

  den = { lib, ... }: {
    attributes =
      let
        impermanentType = lib.types.submodule {
          options = lib.genAttrs [ "files" "directories" ] (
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

      persist = {
        files = [ "/etc/machine-id" ];
        # Persistent=true timers (e.g. the monthly btrfs scrub) only catch up on missed runs with their stamps.
        directories = [ "/var/lib/systemd/timers" ];
      };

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
          // lib.genAttrs [ "directories" "files" ] (
            kind: lib.unique (builtins.concatMap (entry: entry.${kind}) persist)
          );
        };

      provides.to-users.homeManager =
        {
          host,
          config,
          persistHome,
          ...
        }:
        {
          home.persistence.${host.settings.impermanence.path} = lib.genAttrs [ "directories" "files" ] (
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
