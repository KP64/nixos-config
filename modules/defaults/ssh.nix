{ den, ... }:
{
  den.default = {
    nixos =
      {
        host,
        lib,
        pkgs,
        ...
      }:
      {
        # TODO: Add crowdsec with SSH trap for Servers and "mobile" devices.
        services.openssh = {
          enable = true;
          hostKeys =
            let
              persistentSSHDir = "${lib.optionalString (host.hasAspect den.aspects.impermanence) host.settings.impermanence.path}/etc/ssh";
            in
            [
              {
                path = "${persistentSSHDir}/ssh_host_ed25519_key";
                type = "ed25519";
              }
              {
                path = "${persistentSSHDir}/ssh_host_mldsa44_ed25519_key";
                type = "mldsa44-ed25519";
              }
            ];
          openFirewall = host.isServer;
          startWhenNeeded = !host.isServer;
          # Only trust users.users.<name>.openssh.authorizedKeys.*
          authorizedKeysInHomedir = false;
          settings = {
            AllowUsers =
              host.users
              |> builtins.attrValues
              |> builtins.filter (u: u.isAdmin)
              |> map (u: u.name);
            PermitRootLogin = "no";
            PasswordAuthentication = false;
            KbdInteractiveAuthentication = false;
            PubkeyAuthOptions = "touch-required verify-required";
            Banner = toString (
              pkgs.writeText "ssh_banner" ''
                Unauthorized connection is disallowed.
                This connection may be monitored.
                Although you are most likely an adversary I can only
                ask you to be a bro and disclose how you got in after
                you've finished with your shenanigans X).
              ''
            );
          };
        };
      };

    homeManager =
      {
        nixosConfig ? null,
        lib,
        pkgs,
        ...
      }:
      {
        programs.ssh = {
          enable = true;
          package = lib.mkIf (nixosConfig == null) pkgs.openssh;
          enableDefaultConfig = false;
        };
        services.ssh-agent.enable = true;
      };
  };
}
