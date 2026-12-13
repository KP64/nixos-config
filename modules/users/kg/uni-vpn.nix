{
  # TODO: Remove this when done with Project.
  den.aspects.kg.provides.to-hosts.nixos =
    {
      host,
      config,
      lib,
      pkgs,
      ...
    }:
    let
      passPath = "/run/openvpn-uni/pass";
      secretTemplate = "uni-vpn";
    in
    lib.optionalAttrs host.isDesktop {
      sops = {
        secrets =
          [
            "remote"
            "ca"
            "cert"
            "key"
          ]
          |> map (s: {
            "uni-vpn/${s}".sopsFile = ./secrets.yaml;
          })
          |> lib.mergeAttrsList;
        templates.${secretTemplate}.content = ''
          client
          dev tun
          proto tcp
          remote ${config.sops.placeholder."uni-vpn/remote"} 7073
          resolv-retry infinite
          nobind

          user nobody
          group nobody

          persist-key
          persist-tun
          remote-cert-tls server
          cipher AES-256-CBC
          auth SHA512

          verb 5

          <ca>
          ${config.sops.placeholder."uni-vpn/ca"}
          </ca>
          <cert>
          ${config.sops.placeholder."uni-vpn/cert"}
          </cert>
          <key>
          ${config.sops.placeholder."uni-vpn/key"}
          </key>
        '';
      };

      systemd = {
        network.networks."50-vpn" = {
          matchConfig.Name = "tun*";
          linkConfig.Unmanaged = true;
        };
        services.openvpn-uni.serviceConfig = {
          RuntimeDirectory = "openvpn-uni";
          RuntimeDirectoryMode = "0700";
          ExecStartPre = [
            "${pkgs.writers.writeNu "openvpn-uni-askpass" # nu
              ''${lib.getExe' pkgs.systemdMinimal "systemd-ask-password"} "VPN Key-Passwort:" | save -f ${passPath}''
            }"
          ];
        };
      };

      services.openvpn.servers.uni = {
        autoStart = false;
        config = ''
          config ${config.sops.templates.${secretTemplate}.path}
          askpass ${passPath}

          # Ignore all pushed routes and DNS options; keep only the tunnel IP
          route-nopull

          route 10.151.0.0 255.255.0.0
          route 10.240.0.0 255.255.0.0
          route 131.220.0.0 255.255.0.0
        '';
      };
    };
}
