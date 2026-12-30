{ inputs, ... }: {
  flake-file.inputs.lanzaboote = {
    type = "github";
    owner = "nix-community";
    repo = "lanzaboote";
    inputs = {
      nixpkgs.follows = "nixpkgs";
      pre-commit.follows = "";
    };
  };

  den.aspects.boot._.secure = { lib, ... }: {
    settings.measuredPcrs = lib.mkOption {
      default = [
        0
        1
        2
        3
        4
        7
      ];
      type = with lib.types; listOf (ints.between 0 15);
      example = [
        0
        4
        7
      ];
      description = ''
        PCRs owned by the firmware. The authoriative description is in the TCG document.
        https://uapi-group.org/specifications/specs/linux_tpm_pcr_registry/
      '';
    };

    provides.to-users.homeManager = { user, pkgs, ... }: {
      home.packages = lib.optional user.isAdmin pkgs.sbctl;
    };

    persist = { config, ... }: {
      directories =
        lib.optional config.boot.lanzaboote.enable config.boot.lanzaboote.pkiBundle
        # pcrlock.json records the TPM NV index of the policy. Losing it makes every boot allocate a new one until NV is full.
        # Whole directory: systemd writes it atomically (rename), which fails on a bind-mounted file.
        ++ lib.optional config.boot.lanzaboote.measuredBoot.enable "/var/lib/systemd";
    };

    nixos = { host, config, ... }: {
      imports = [ inputs.lanzaboote.nixosModules.default ];

      boot = {
        # Lanzaboote currently replaces the systemd-boot module.
        # This setting is usually set to true in configuration.nix
        # generated at installation time.
        # So we force it to false for now.
        loader.systemd-boot.enable = lib.mkForce false;
        lanzaboote = {
          enable = true;
          pkiBundle = "/var/lib/sbctl";
          # TODO: Systemd has support now. Remove when lanzaboote catches up.
          configurationLimit = lib.mkIf config.boot.lanzaboote.measuredBoot.enable 4;
          bootCounting.initialTries = config.boot.loader.systemd-boot.bootCounting.tries;
          measuredBoot = {
            enable = config.boot.lanzaboote.measuredBoot.pcrs != [ ];
            pcrs = host.settings.boot.secure.measuredPcrs;
            autoCryptenroll = {
              # TODO: Enable this automatically on devices that use TPM as the LUKS disk unlocking mechanism
              #       See https://github.com/nix-community/disko/pull/1280
              # enable = true;
              autoReboot = true;
              # TODO: Make device a setting in the host aspect
              #        -> The device should then be used as the device in the disko config too
              device = config.boot.initrd.luks.devices.cryptroot.device;
            };
          };
          autoGenerateKeys.enable = true;
          autoEnrollKeys = {
            enable = true;
            autoReboot = true;
          };
        };
      };
    };
  };
}
