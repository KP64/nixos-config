{ self, inputs, ... }: {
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

      ageYubikeys = user: builtins.filter (yubi: yubi.ageplugin != null) user.yubikeys;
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

          sops = {
            age = {
              # TODO: Change to PQ key
              sshKeyFile =
                (lib.findFirst (
                  key: key.type == "ed25519"
                ) (throw "sops-nix needs an ed25519 SSH host key") config.services.openssh.hostKeys).path;
              plugins = lib.optionals anyUserHasYubikey (mkPlugins pkgs);
            };
            defaultSopsFile =
              let
                path = "${self}/modules/hosts/${config.networking.hostName}/secrets.yaml";
              in
              lib.mkIf (builtins.pathExists path) path;
          };
        };
    };
}
