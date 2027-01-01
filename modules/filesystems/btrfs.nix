{ den, lib, ... }:
let
  rootVol = "/root";
  homeVol = "/home";
in
{
  den.aspects.fs._.btrfs-impermanent = {
    includes = with den.aspects; [
      impermanence
      fs._.disk
    ];

    settings = {
      keep = lib.mkOption {
        type = lib.types.ints.positive;
        default = 10;
        description = "Archives of the wiped subvolumes kept each, i.e. the state of the last boots.";
        example = 20;
      };
      mountOptions = lib.mkOption {
        type = lib.types.listOf lib.types.nonEmptyStr;
        default = [
          "compress=zstd"
          "noatime"
        ];
        description = "Mount options of every subvolume.";
        example = [ ];
      };
    };

    nixos =
      {
        host,
        config,
        pkgs,
        utils,
        ...
      }:
      let
        inherit (host.settings.fs.btrfs-impermanent) keep mountOptions;
        device = config.fileSystems."/".device;
        btrfs = {
          type = "btrfs";
          extraArgs = [ "-f" ];
          subvolumes = builtins.mapAttrs (_: mountpoint: { inherit mountpoint mountOptions; }) {
            ${rootVol} = "/";
            "/nix" = "/nix";
            ${homeVol} = homeVol;
            "/persist" = host.settings.impermanence.path;
          };
        };
      in
      {
        # fs.luks sets the root partition's content itself and holds btrfs inside.
        disko.devices.disk.${host.name}.content.partitions.root = {
          size = "100%";
        }
        // lib.setAttrByPath (
          [ "content" ] ++ lib.optional (host.hasAspect den.aspects.fs._.luks) "content"
        ) btrfs;

        services.btrfs.autoScrub.enable = true;

        fileSystems.${homeVol}.neededForBoot = true;

        boot.initrd.systemd = {
          # Stage 1 only holds store paths it knows of: a script service's are added, an ExecStart's are not.
          # It follows ELF dependencies only, not a script's #! interpreter, so nushell is listed too.
          storePaths = [
            config.boot.initrd.systemd.services.wipe-subvolumes.serviceConfig.ExecStart
            pkgs.nushell
          ];

          services.wipe-subvolumes = {
            description = "Archive the wiped btrfs subvolumes and create empty ones";
            unitConfig.DefaultDependencies = false;
            wantedBy = [ "initrd.target" ];
            before = [ "sysroot.mount" ];
            requires = [ "${utils.escapeSystemdPath device}.device" ];
            after = [
              "${utils.escapeSystemdPath device}.device"
              "local-fs-pre.target"
            ];
            serviceConfig = {
              Type = "oneshot";
              ExecStart =
                pkgs.writers.writeNu "wipe-subvolumes" # nu
                  ''
                    # Archive root and home instead of deleting them, so forgotten state can be recovered,
                    # and replace them with empty subvolumes.

                    const top: path = "/btrfs_tmp"
                    const device: path = "${device}"
                    # Archives kept per subvolume, i.e. the state of the last boots.
                    const keep = ${toString keep}
                    const subvolumes = [${
                      toString (
                        map (lib.removePrefix "/") [
                          rootVol
                          homeVol
                        ]
                      )
                    }]


                    # Move a subvolume into old_roots, named after its last change, and create an empty one.
                    def rotate [name: path]: nothing -> nothing {
                        let current = $top | path join $name
                        let archives = $top | path join old_roots $name
                        mkdir $archives
                        if ($current | path exists) {
                            let modified = ls --directory $current | first --strict | get modified
                            let target = $archives | path join ($modified | format date %Y-%m-%d_%H:%M:%S)
                            # mv into an existing directory would nest the subvolume inside it.
                            if ($target | path exists) {
                                error make --unspanned $"($target) exists"
                            }
                            mv $current $target
                        }
                        ^btrfs subvolume create $current
                    }

                    # Run in the initrd before / is mounted.
                    def main []: nothing -> nothing {
                        mkdir $top
                        ^mount --options subvol=/ $device $top
                        try {
                            for name in $subvolumes { rotate $name }
                            # Last, so a failed delete never keeps / or /home from being replaced.
                            # Names are timestamps, so the oldest sort first.
                            for name in $subvolumes {
                                for archive in (ls ($top | path join old_roots $name) | sort-by name | drop $keep) {
                                    ^btrfs subvolume delete --recursive $archive.name
                                }
                            }
                        } finally {
                            ^umount $top
                        }
                    }
                  '';
            };
          };
        };
      };
  };
}
