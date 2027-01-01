{ den, ... }:
{
  den.aspects.fs._.luks._.fido = {
    includes = [ den.aspects.fs._.luks ];

    nixos =
      { host, ... }:
      let
        inherit (host.settings.fs.luks) name installKey;
      in
      {
        boot.initrd.luks.devices.${name}.crypttabExtraOpts = [ "fido2-device=auto" ];

        # Disko's enrollFido2 enrolls only one key and wipes the install key in the same step.
        # Enroll a main and a backup Passkey instead. Slot 0 (the install key) is wiped
        # by the last enrollment only, so a failed enrollment never locks the disk.
        disko.devices.disk.${host.name}.content.partitions.root.content.postCreateHook = ''
          read -rp "Plug in ONLY the main Passkey, then press Enter."
          systemd-cryptenroll --fido2-device=auto --unlock-key-file=${installKey} "''${device}"
          read -rp "Swap it for ONLY the backup Passkey, then press Enter."
          systemd-cryptenroll --fido2-device=auto --unlock-key-file=${installKey} --wipe-slot=0 "''${device}"
        '';
      };
  };
}
