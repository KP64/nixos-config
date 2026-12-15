{
  den.default.nixos = { config, ... }: {
    sops.secrets.root_password = {
      neededForUsers = true;
      key = "password";
      sopsFile = ./secrets.yaml;
    };

    users.users.root.hashedPasswordFile = config.sops.secrets.root_password.path;
  };
}
