{ lib, ... }: {
  den.default = {
    # UIDs and GIDs are allocated, not declared. Keep userborn's files so ownership in /persist and /home stays stable.
    # Persist the whole directory: userborn writes a temporary file and renames it over the target,
    # which fails on a bind-mounted file and replaces a symlink.
    persist = { config, ... }: {
      directories = lib.optional config.services.userborn.enable config.services.userborn.passwordFilesLocation;
    };

    nixos = {
      services.userborn = {
        enable = true;
        # Outside /etc on every host: /etc can't be persisted as a whole, and impermanence
        # bind-mounts /var/lib/nixos in the initrd, before userborn runs.
        passwordFilesLocation = "/var/lib/nixos";
      };
      users.mutableUsers = false;
    };
  };
}
