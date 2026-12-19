{ den, ... }:
{
  # NOTE: Should something not work with decryption run:
  #         systemctl --user daemon-reload
  #         systemctl --user restart sops-nix
  den.aspects.kg.homeManager =
    { config, lib, ... }:
    let
      primaryYubiKey = "alibaba";
      fallbackYubiKey = "morgiana";

      sshDir = "${config.home.homeDirectory}/.ssh";

      # Settings for hosts that must only accept your YubiKeys
      yubikeyOnly = keyService: {
        IdentityFile = map (sshKey: "${sshDir}/${sshKey}") [
          "id_ed25519_sk_${primaryYubiKey}_${keyService}"
          "id_ed25519_sk_${fallbackYubiKey}_${keyService}"
        ];
        IdentitiesOnly = true;
        IdentityAgent = "none";
        PubkeyAcceptedAlgorithms = "sk-ssh-ed25519@openssh.com";
        PreferredAuthentications = "publickey";
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        ForwardAgent = false;

        # StrictHostKeyChecking = "yes";
        # UpdateHostKeys = "no";
        # HostKeyAlgorithms = "ssh-ed25519";
      };
    in
    lib.mkMerge [
      (
        {
          service =
            ../keys
            |> lib.fileset.toList
            |> map (
              key:
              key
              |> toString
              |> (builtins.match ".+_([[:alpha:]]+).pub")
              |> builtins.head
            );
          key = [
            primaryYubiKey
            fallbackYubiKey
          ];
        }
        |> lib.mapCartesianProduct (
          { service, key }:
          let
            name = "id_ed25519_sk_${key}_${service}";
          in
          {
            home.file.".ssh/${name}.pub".source = ../keys/${name}.pub;
            sops.secrets."ssh-stubs/${service}/${key}".path = "${sshDir}/${name}";
          }
        )
        |> lib.foldl lib.recursiveUpdate { }
      )
      {
        programs.ssh = {
          enable = true;
          enableDefaultConfig = false;

          # FIXME: this is some horrendous shit. Refactor this and the whole networking stuff.
          # TODO: Add more services
          settings =
            (
              den.hosts
              |> builtins.attrValues
              |> lib.concatMap builtins.attrValues
              |> builtins.filter (host: host.isServer)
              |> map (
                host:
                lib.nameValuePair host.name (
                  yubikeyOnly "servers" // { HostName = "fd34:683f:dc06::${host.ipv6Token}"; }
                )
              )
              |> lib.listToAttrs
            )
            // {
              "github.com" = yubikeyOnly "github" // {
                User = "git";
              };
              "gitlab.informatik.uni-bonn.de" = yubikeyOnly "gitlab";
              "git.cs.uni-bonn.de" = yubikeyOnly "pggitlab";
            };
        };
      }
    ];
}
