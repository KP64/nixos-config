{
  # TODO: Allow standard ed25519 keys on Servers for Scripts, etc.
  den.aspects.kg.homeManager =
    {
      user,
      config,
      lib,
      pkgs,
      ...
    }:
    let
      usr = {
        name = "KP64";
        inherit (user) email;
      };
      sshDir = "${config.home.homeDirectory}/.ssh";
      allowedSignersFile = "${sshDir}/allowed_signers";
      yubikeys = map (yk: yk.name) user.yubikeys;

      keyFile = yubikey: service: "id_ed25519_sk_${yubikey}_${service}.pub";
      # The wrapper below swaps in another YubiKey's key when this one is absent.
      signingKey = "${sshDir}/${keyFile (builtins.head yubikeys) "signing"}";

      # git and jj take only one signing key, so their ssh-keygen is swapped for
      # a wrapper that signs with whichever YubiKey's signing key is plugged in.
      sshSign = toString (
        pkgs.writers.writeNu "ssh-keygen-yubikeys"
          {
            # stdin is never a tty here, so ssh-keygen asks for the FIDO PIN through askpass.
            makeWrapperArgs = [
              "--set"
              "SSH_ASKPASS"
              "${pkgs.openssh-askpass}/libexec/gtk-ssh-askpass"
            ];
          }
          # nu
          ''
            def --wrapped main [...args: string] {
                if ($args | first 2) != ["-Y" "sign"] { exec ssh-keygen ...$args }

                # git passes the file to sign, jj pipes the data in; keep stdin for retries.
                let data = if (is-terminal --stdin) {
                    null
                } else {
                    cat | into binary
                }
                for key in (glob ~/.ssh/id_ed25519_sk_*_signing.pub) {
                    let attempt = $args | each { if ($in | str ends-with "_signing.pub") { $key } else { $in } }
                    try {
                        $data | ssh-keygen ...$attempt
                        return
                    }
                }
                error make "no YubiKey could sign"
            }
          ''
      );
    in
    {
      home.file.".ssh/allowed_signers".text =
        yubikeys
        |> map (
          yubikey:
          ''${usr.email} namespaces="git" ${builtins.readFile ../../keys/${keyFile yubikey "signing"}}''
        )
        |> lib.concatLines;

      programs = {
        git-cliff.enable = true;
        gitui.enable = true;
        git = {
          enable = true;
          lfs.enable = true;
          settings = {
            user = usr;
            init.defaultBranch = "main";
            gpg.ssh = {
              inherit allowedSignersFile;
              program = sshSign;
            };
          };
          signing = {
            signByDefault = true;
            format = "ssh";
            key = signingKey;
          };
        };

        jjui.enable = true;
        jujutsu = {
          enable = true;
          settings = {
            user = usr;
            ui.default-command = [ "log" ];
            signing = {
              behavior = "own";
              backend = "ssh";
              key = signingKey;
              backends.ssh = {
                allowed-signers = allowedSignersFile;
                program = sshSign;
              };
            };
          };
        };
      };
    };
}
