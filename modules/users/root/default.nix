{
  den.default.nixos = { config, ... }: {
    sops.secrets.root_password = {
      neededForUsers = true;
      sopsFile = ./passwd.bin;
      format = "binary";
    };

    users.users.root.hashedPasswordFile = config.sops.secrets.root_password.path;
  };
}
