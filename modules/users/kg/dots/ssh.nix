toplevel: {
  # NOTE: Should something not work with decryption run:
  #         systemctl --user daemon-reload
  #         systemctl --user restart sops-nix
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

      servers = toplevel.config.lib.flake.util.hostsWith (host: host.isServer);
      inherit (toplevel.config.lib.flake.network) addressesOf;
    in
    lib.optionalAttrs (!host.isServer) {
      home.file = lib.genAttrs' keys (
        key:
        lib.nameValuePair ".ssh/${keyName key}.pub" {
          force = true;
          source = ../keys/${keyName key}.pub;
        }
      );

      sops.secrets = lib.genAttrs' keys (
        key:
        lib.nameValuePair "ssh-stubs/${key.service}/${key.yubikey}" { path = "${sshDir}/${keyName key}"; }
      );

      programs.ssh = {
        enable = true;
        enableDefaultConfig = false;
        settings =
          lib.genAttrs' servers (
            host:
            let
              hostAddrs = addressesOf host.name;
            in
            lib.nameValuePair host.name (
              yubikeyOnly "servers"
              // lib.optionalAttrs (hostAddrs != [ ]) {
                HostName = builtins.head hostAddrs;
              }
            )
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
