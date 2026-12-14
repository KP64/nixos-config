{ self, inputs, ... }: {
  flake-file.inputs.sops-nix = {
    type = "github";
    owner = "Mic92";
    repo = "sops-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.default = {
    homeManager.imports = [ inputs.sops-nix.homeModules.default ];

    nixos = { config, lib, ... }: {
      imports = [ inputs.sops-nix.nixosModules.default ];

      # NOTE: Generate keys no matter if openssh is enabled or not
      #         -> Needed for Sops-Nix
      services.openssh.generateHostKeys = true;

      sops = {
        age.sshKeyFile = "/etc/ssh/ssh_host_ed25519_key";
        defaultSopsFile =
          let
            path = "${self}/modules/hosts/${config.networking.hostName}/secrets.yaml";
          in
          lib.mkIf (builtins.pathExists path) path;
        secrets.root_password = {
          neededForUsers = true;
          key = "password";
          sopsFile = "${self}/secrets/root-password.yaml";
        };
      };
      users.users.root.hashedPasswordFile = config.sops.secrets.root_password.path;
    };
  };
}
