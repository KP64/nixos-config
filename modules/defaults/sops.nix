{ inputs, ... }: {
  flake-file.inputs.sops-nix = {
    type = "github";
    owner = "Mic92";
    repo = "sops-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.default =
    let
      mkPlugins =
        pkgs: with pkgs; [
          age
          age-plugin-yubikey
        ];

      ageYubikeys = user: builtins.filter (yubi: yubi.age != null) user.yubikeys;

      keyDir = "/var/lib/sops-nix";
    in
    {
      homeManager =
        {
          user,
          lib,
          pkgs,
          ...
        }:
        let
          plugins = mkPlugins pkgs;
        in
        {
          imports = [ inputs.sops-nix.homeModules.default ];

          config = lib.mkMerge [
            (lib.mkIf (user.yubikeys != [ ]) {
              sops.age = { inherit plugins; };
              home.packages = plugins;
            })
            # Keep the oneshot "active" after a successful decryption, so later
            # insertions don't rerun it. Only a failed (or never run) unit restarts.
            (lib.mkIf (ageYubikeys user != [ ]) {
              systemd.user.services.sops-nix.Service.RemainAfterExit = true;
            })
          ];
        };

      persist.directories = [ keyDir ];

      nixos =
        {
          host,
          config,
          lib,
          pkgs,
          ...
        }:
        let
          users = lib.attrValues host.users;
          anyUserHasYubikey = builtins.any (user: user.yubikeys != [ ]) users;
        in
        {
          imports = [ inputs.sops-nix.nixosModules.default ];

          # modules/files/sops.nix skips hosts without a key, so building is what fails.
          assertions = [
            {
              assertion = config.sops.secrets == { } || builtins.pathExists ../hosts/${host.name}/age.pub;
              message = "Host ${host.name} uses sops secrets but has no modules/hosts/${host.name}/age.pub. Add it, run `nix run .#write-files` and `sops updatekeys` on its secret files.";
            }
          ];

          # NOTE: Generate keys no matter if openssh is enabled or not
          #         -> Needed for Sops-Nix
          services.openssh.generateHostKeys = true;

          # Inserting a YubiKey makes every user manager start sops-nix.service.
          # A start job is a no-op on an active unit and reruns a failed one.
          services.udev.extraRules =
            users
            |> lib.concatMap ageYubikeys
            |> map (yubi: {
              inherit (yubi) vendorID modelID;
            })
            |> lib.unique
            |> map (
              { vendorID, modelID }: ''
                ACTION=="add",\
                 SUBSYSTEM=="usb",\
                 ENV{DEVTYPE}=="usb_device",\
                 ENV{ID_VENDOR_ID}=="${vendorID}",\
                 ENV{ID_MODEL_ID}=="${modelID}",\
                 TAG+="systemd",\
                 ENV{SYSTEMD_USER_WANTS}+="sops-nix.service"
              ''
            )
            |> lib.concatLines;

          sops.age = {
            keyFile = "${keyDir}/key.txt";
            plugins = lib.optionals anyUserHasYubikey (mkPlugins pkgs);
          };
        };
    };
}
