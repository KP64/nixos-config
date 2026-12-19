{
  den.aspects.kg =
    { host, lib, ... }:
    let
      secretTemplate = "uni-vpn";
    in
    lib.optionalAttrs (!host.isServer) {
      homeManager = { config, lib, ... }: {
        sops = {
          secrets = lib.genAttrs' [
            "remote"
            "ca"
            "cert"
            "key"
            "pass"
          ] (s: lib.nameValuePair "uni/vpn/${s}" { });
          templates.${secretTemplate}.content = ''
            client
            dev tun
            proto tcp
            remote ${config.sops.placeholder."uni/vpn/remote"} 7073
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
            ${config.sops.placeholder."uni/vpn/ca"}
            </ca>
            <cert>
            ${config.sops.placeholder."uni/vpn/cert"}
            </cert>
            <key>
            ${config.sops.placeholder."uni/vpn/key"}
            </key>
          '';
        };
      };

      provides.to-hosts.nixos = { config, ... }: {
        systemd.network.networks."50-vpn" = {
          matchConfig.Name = "tun*";
          linkConfig.Unmanaged = true;
        };

        services.openvpn.servers.uni = {
          autoStart = false;
          config =
            let
              inherit (config.home-manager.users.kg) sops;
            in
            ''
              config ${sops.templates.${secretTemplate}.path}
              askpass ${sops.secrets."uni/vpn/pass".path}

              # Ignore all pushed routes and DNS options; keep only the tunnel IP
              route-nopull

              route 10.151.0.0 255.255.0.0
              route 10.240.0.0 255.255.0.0
              route 131.220.0.0 255.255.0.0
            '';
        };
      };
    };
}
