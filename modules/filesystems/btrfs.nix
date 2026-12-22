{ den, ... }:
{
  den.aspects.fs._.btrfs = { lib, ... }: {
    settings.device = lib.mkOption {
      type = lib.types.nonEmptyStr;
      description = "Disk for the main device.";
      example = "/dev/disk/by-id/ata-SAMSUNG_SSD_123";
    };

    nixos =
      {
        host,
        pkgs,
        utils,
        ...
      }:
      let
        luksName = "cryptroot";
        # Temporary key used only while installing. Wiped once both YubiKeys are enrolled.
        installKey = "/tmp/${luksName}.key";
        impermanent = host.hasAspect den.aspects.impermanence;
        homeVol = "/home";
      in
      {
        services.btrfs.autoScrub.enable = true;

        fileSystems.${homeVol}.neededForBoot = lib.mkIf impermanent true;

        disko.devices.disk.main = {
          type = "disk";
          inherit (host.settings.fs.btrfs) device;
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
                    if [[ ! -e ${installKey} ]]; then
                      (
                        umask 077
                        openssl rand -hex 32 >"${installKey}"
                      )
                    fi
                  '';
                  # Disko's enrollFido2 enrolls only one key and wipes the install key in the same step.
                  # Enroll a main and a backup YubiKey instead. Slot 0 (the install key) is wiped
                  # by the last enrollment only, so a failed enrollment never locks the disk.
                  postCreateHook = ''
                    # Disko defines device; fail loudly if that ever changes.
                    luks_device=''${device:?device must be set by disko}
                    # Listed separately so a failing listing aborts instead of looking like "no fido2".
                    slots=$(systemd-cryptenroll "''${luks_device}")
                    if ! grep -qw fido2 <<< "''${slots}"; then
                      read -rp "Plug in ONLY the main YubiKey, then press Enter."
                      systemd-cryptenroll --fido2-device=auto --unlock-key-file=${installKey} "''${luks_device}"
                      read -rp "Unplug it, plug in ONLY the backup YubiKey, then press Enter."
                      systemd-cryptenroll --fido2-device=auto --unlock-key-file=${installKey} --wipe-slot=0 "''${luks_device}"
                    fi
                  '';
                  settings = {
                    allowDiscards = true;
                    crypttabExtraOpts = [ "fido2-device=auto" ];
                  };
                  content = {
                    type = "btrfs";
                    extraArgs = [ "-f" ];
                    subvolumes =
                      lib.mapAttrs
                        (_: mountpoint: {
                          inherit mountpoint;
                          mountOptions = [
                            "compress=zstd"
                            "noatime"
                          ];
                        })
                        (
                          {
                            "/root" = "/";
                            "/nix" = "/nix";
                            ${homeVol} = homeVol;
                          }
                          // lib.optionalAttrs impermanent { "/persist" = host.settings.impermanence.path; }
                        );
                  };
                };
              };
            };
          };
        };

        boot.initrd.systemd.services.wipe-subvolumes =
          let
            luksDevice = "/dev/mapper/${luksName}";
          in
          lib.mkIf impermanent {
            description = "Archive the wiped btrfs subvolumes and create empty ones";
            unitConfig.DefaultDependencies = false;
            serviceConfig = {
              Type = "oneshot";
              ExecStart = lib.getExe (
                pkgs.writeShellApplication {
                  name = "wipe-subvolumes";
                  text =
                    let
                      # Archives per subvolume kept no matter how old.
                      keepArchives = 5;
                      tmpDir = "/btrfs_tmp";
                      archiveDir = "${tmpDir}/old_roots";
                    in
                    # bash
                    ''
                      mkdir -p ${tmpDir}
                      mount -o subvol=/ ${luksDevice} ${tmpDir}
                      trap 'umount ${tmpDir}' EXIT

                      # Bash builtins (EPOCHSECONDS, printf %()T) instead of forking date on the boot path.
                      # Archive names are timestamps, so archives older than the cutoff sort before it.
                      printf -v cutoff '%(%Y-%m-%d_%H:%M:%S)T' $(( EPOCHSECONDS - 30 * 24 * 60 * 60 ))
                      shopt -s nullglob

                      # Subvolumes replaced by empty ones on every boot.
                      for subvol in root home; do
                        current="${tmpDir}/''${subvol}"
                        archives_of="${archiveDir}/''${subvol}"

                        # Archive the last state instead of deleting it, so forgotten state can be recovered.
                        if [[ -e ''${current} ]]; then
                          mkdir -p "''${archives_of}"
                          mtime=$(stat -c %Y "''${current}")
                          printf -v target '%s/%(%Y-%m-%d_%H:%M:%S)T' "''${archives_of}" "''${mtime}"
                          # Never mv onto an existing archive: that would nest the subvolume inside it.
                          if [[ -e ''${target} ]]; then
                            target="''${target}_''${EPOCHSECONDS}"
                          fi
                          mv "''${current}" "''${target}"
                        fi

                        # Create the new subvolume before cleanup, so a failed cleanup never blocks boot.
                        btrfs subvolume create "''${current}"

                        # Delete archives older than 30 days, but always keep the newest ${toString keepArchives}:
                        # a wrong clock in the initrd must not delete every archive.
                        # The glob sorts oldest first, so stop at the first archive inside the 30 days.
                        archives=("''${archives_of}"/*)
                        deletable=$(( ''${#archives[@]} - ${toString keepArchives} ))
                        if (( deletable > 0 )); then
                          for old in "''${archives[@]:0:deletable}"; do
                            [[ ''${old##*/} < ''${cutoff} ]] || break
                            btrfs subvolume delete --recursive "''${old}" || echo "Could not delete ''${old}" >&2
                          done
                        fi
                      done
                    '';
                }
              );
            };
            wantedBy = [ "initrd.target" ];
            before = [ "sysroot.mount" ];
            requires = [ "${utils.escapeSystemdPath luksDevice}.device" ];
            after = [
              "${utils.escapeSystemdPath luksDevice}.device"
              "local-fs-pre.target"
            ];
          };
      };
  };
}
