{ den, ... }:
{
  den.aspects.fs._.btrfs-impermanent-fido = { lib, ... }: {
    settings.device = lib.mkOption {
      type = lib.types.nonEmptyStr;
      description = "Disk for the main device.";
      example = "/dev/disk/by-id/ata-SAMSUNG_SSD_123";
    };

    includes = [ den.aspects.impermanence ];

    nixos =
      {
        host,
        config,
        pkgs,
        utils,
        ...
      }:
      let
        luksName = "cryptroot";
        # Temporary key used only while installing. Wiped once both Passkeys are enrolled.
        installKey = "/tmp/${luksName}.key";
        rootVol = "/root";
        homeVol = "/home";
      in
      {
        services.btrfs.autoScrub.enable = true;

        fileSystems.${homeVol}.neededForBoot = true;

        disko.devices.disk.main = {
          type = "disk";
          inherit (host.settings.fs.btrfs-impermanent-fido) device;
          content = {
            type = "gpt";
            partitions = {
              ESP = {
                size = "1G";
                type = "EF00";
                content = {
                  type = "filesystem";
                  format = "vfat";
                  mountpoint = "/boot";
                  mountOptions = [ "umask=0077" ];
                };
              };
              luks = {
                size = "100%";
                content = {
                  type = "luks";
                  name = luksName;
                  passwordFile = installKey;
                  preCreateHook = ''
                    # No trailing newline: disko strips it from the passphrase, systemd-cryptenroll would not.
                    key=$(openssl rand -hex 32)
                    install -m 600 /dev/null ${installKey}
                    printf '%s' "''${key}" >${installKey}
                  '';
                  # Disko's enrollFido2 enrolls only one key and wipes the install key in the same step.
                  # Enroll a main and a backup Passkey instead. Slot 0 (the install key) is wiped
                  # by the last enrollment only, so a failed enrollment never locks the disk.
                  postCreateHook = ''
                    read -rp "Plug in ONLY the main Passkey, then press Enter."
                    systemd-cryptenroll --fido2-device=auto --unlock-key-file=${installKey} "''${device}"
                    read -rp "Swap it for ONLY the backup Passkey, then press Enter."
                    systemd-cryptenroll --fido2-device=auto --unlock-key-file=${installKey} --wipe-slot=0 "''${device}"
                  '';
                  settings = {
                    allowDiscards = true;
                    crypttabExtraOpts = [ "fido2-device=auto" ];
                  };
                  content = {
                    type = "btrfs";
                    extraArgs = [ "-f" ];
                    subvolumes =
                      builtins.mapAttrs
                        (_: mountpoint: {
                          inherit mountpoint;
                          mountOptions = [
                            "compress=zstd"
                            "noatime"
                          ];
                        })
                        {
                          ${rootVol} = "/";
                          "/nix" = "/nix";
                          ${homeVol} = homeVol;
                          "/persist" = host.settings.impermanence.path;
                        };
                  };
                };
              };
            };
          };
        };

        boot.initrd.systemd =
          let
            luksDevice = "/dev/mapper/${luksName}";
          in
          {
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
              requires = [ "${utils.escapeSystemdPath luksDevice}.device" ];
              after = [
                "${utils.escapeSystemdPath luksDevice}.device"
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
                      const device: path = "${luksDevice}"
                      # Archives kept per subvolume, i.e. the state of the last boots.
                      const keep = 10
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
