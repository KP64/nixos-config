{ den, ... }: {
  # NOTE: Should something not work with decryption run:
  #         systemctl --user daemon-reload
  #         systemctl --user restart sops-nix
  # TODO: this is some horrendous shit. Refactor this and the whole networking stuff.
  den.aspects.kg.homeManager =
    {
      host,
      user,
      config,
      lib,
      pkgs,
      ...
    }:
    let
      sshDir = "${config.home.homeDirectory}/.ssh";
      yubikeys = map (yk: yk.name) user.yubikeys;
      keyName = { yubikey, service }: "id_ed25519_sk_${yubikey}_${service}";
      keys = lib.cartesianProduct {
        yubikey = yubikeys;
        service = [
          "servers"
          "signing"
        ]
        ++ builtins.attrNames config.forges;
      };

      # Settings for hosts that must only accept your YubiKeys
      yubikeyOnly = service: {
        IdentityFile = map (yubikey: "${sshDir}/${keyName { inherit yubikey service; }}") yubikeys;
        IdentitiesOnly = true;
        IdentityAgent = "none";
        PubkeyAcceptedAlgorithms = "sk-ssh-ed25519@openssh.com";
        PreferredAuthentications = "publickey";
      };

      servers =
        den.hosts
        |> builtins.attrValues
        |> lib.concatMap builtins.attrValues
        |> builtins.filter (host: host.isServer);
    in
    lib.optionalAttrs (!host.isServer) {
      home.file =
        keys
        |> map (
          key:
          lib.nameValuePair ".ssh/${keyName key}.pub" {
            force = true;
            source = ../keys/${keyName key}.pub;
          }
        )
        |> lib.listToAttrs;

      sops.secrets =
        keys
        |> map (
          key:
          lib.nameValuePair "ssh-stubs/${key.service}/${key.yubikey}" { path = "${sshDir}/${keyName key}"; }
        )
        |> lib.listToAttrs;

      programs.ssh = {
        enable = true;
        enableDefaultConfig = false;
        settings =
          (
            servers
            |> map (
              host:
              lib.nameValuePair host.name (
                yubikeyOnly "servers" // { HostName = "fd34:683f:dc06::${host.ipv6Token}"; }
              )
            )
            |> lib.listToAttrs
          )
          // lib.mapAttrs' (
            service: forge:
            lib.nameValuePair forge.host (
              yubikeyOnly service
              // {
                User = "git";
                # Pin the forge's host key: ssh accepts no other.
                HostKeyAlgorithms = builtins.head (lib.splitString " " forge.hostKey);
                StrictHostKeyChecking = true;
                GlobalKnownHostsFile = "/dev/null";
                UserKnownHostsFile = toString (
                  pkgs.writeText "known_hosts-${forge.host}" "${forge.host} ${forge.hostKey}\n"
                );
              }
            )
          ) config.forges;
      };
    };
}
