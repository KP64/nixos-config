{
  # NOTE: Just enable SSH everywhere as even non-servers should
  #       be accessible any time for various reasons
  den.default = {
    user = { lib, user, ... }: {
      openssh.authorizedKeys.keyFiles = lib.fileset.toList ../users/${user.name}/keys;
    };

    nixos = { pkgs, ... }: {
      # TODO: Add crowdsec with SSH trap for Servers and "mobile" devices.
      services.openssh = {
        enable = true;
        startWhenNeeded = true;
        # Only trust users.users.<name>.openssh.authorizedKeys.*
        authorizedKeysInHomedir = false;
        settings = {
          PermitRootLogin = "no";
          PasswordAuthentication = false;
          KbdInteractiveAuthentication = false;
          Banner = toString (
            pkgs.writeTextFile {
              name = "ssh_banner";
              text = ''
                Unauthorized connection is disallowed.
                This connection may be monitored.
                Although you are most likely an adversary I can only
                ask you to be a bro and disclose how you got in after
                you've finished with your shenanigans X).
              '';
            }
          );
        };
      };
    };

    homeManager = {
      programs.ssh = {
        enable = true;
        enableDefaultConfig = false;
      };
      services.ssh-agent.enable = true;
    };
  };
}
