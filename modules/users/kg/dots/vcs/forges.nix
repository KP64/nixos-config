{
  den.aspects.kg.homeManager =
    { lib, ... }:
    {
      options.forges = lib.mkOption {
        description = "Forges by key service: each gets its YubiKey keys deployed, an SSH match block and a git signing key.";
        type = lib.types.attrsOf (
          lib.types.submodule {
            options = {
              host = lib.mkOption { type = lib.types.nonEmptyStr; };
              hostKey = lib.mkOption {
                type = lib.types.nonEmptyStr;
                description = "The forge's public SSH host key; the only one ssh accepts for it.";
              };
            };
          }
        );
      };

      config.forges = {
        github = {
          host = "github.com";
          hostKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl";
        };
        gitlab = {
          host = "gitlab.informatik.uni-bonn.de";
          hostKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKoC6vCLBhdmi4fqOuJkJFua3ax0zqOF2VdR3uefu5x6";
        };
        pggitlab = {
          host = "git.cs.uni-bonn.de";
          hostKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPMZiPH0mAaUEUID2iVtWb7FVIl6/KYy88DkNnKLzgJ7";
        };
      };
    };
}
