toplevel@{ den, ... }:
{
  den = {
    hosts.mahdi = {
      isServer = true;
      isBuilder = true;
      isGamingCapable = false;
      isGraphical = false;

      interfaces.eno3 = {
        home.addresses = [ "::220" ];
        connectedTo = [ "switch.LAN3" ];
      };

      # TODO: Use something better?
      settings.fs.disk.device = "/dev/sda";
    };

    aspects.mahdi = {
      includes = with den.aspects.fs._; [
        esp
        btrfs-impermanent
      ];

      nixos = { config, ... }: {
        topology.self.hardware = {
          image = toplevel.config.lib.flake.util.getAsset {
            file = "poweredge-r730.png";
            type = "topology";
            sha256 = "sha256-aS3wAebz8cZrF7Vov3wT/Q69AD/tmrC2EIrrZGimGA0=";
          };
          info = with config.hardware.facter.report.smbios.system; "${manufacturer} ${product}";
        };

        services.usbguard.allowedDevices = [
          {
            id = "1d6b:0002";
            serial = "0000:00:1a.0";
            name = "EHCI Host Controller";
            hash = "ej1WVedyLyUMLiQxzEcrwbY45zCodwV85Kzy7hm2Gv4=";
            parent-hash = "e/RW0mMbM+TSFQxpRiMEfL7/3RJfKVdqffBm9F5qA+E=";
            interfaces = [ "09:00:00" ];
            connect-type = "";
          }
          {
            id = "1d6b:0002";
            serial = "0000:00:1d.0";
            name = "EHCI Host Controller";
            hash = "WHBTxNaEoMGNSNc31KpFNSAeFF4HbLMQgSBqORlC6S8=";
            parent-hash = "jW2YTPWRLeQOE7Q8I2f0pdN13zFYXVQGQoNmr1gDZgg=";
            interfaces = [ "09:00:00" ];
            connect-type = "";
          }
          {
            id = "1d6b:0002";
            serial = "0000:00:14.0";
            name = "xHCI Host Controller";
            hash = "jEP/6WzviqdJ5VSeTUY8PatCNBKeaREvo2OqdplND/o=";
            parent-hash = "rV9bfLq7c2eA4tYjVjwO4bxhm+y6GgZpl9J60L0fBkY=";
            interfaces = [ "09:00:00" ];
            connect-type = "";
          }
          {
            id = "1d6b:0003";
            serial = "0000:00:14.0";
            name = "xHCI Host Controller";
            hash = "XCHNkqbiDxI/M86q3Xx/1NPsFNctpAcKPF2KF9AkPpY=";
            parent-hash = "rV9bfLq7c2eA4tYjVjwO4bxhm+y6GgZpl9J60L0fBkY=";
            interfaces = [ "09:00:00" ];
            connect-type = "";
          }
          {
            id = "413c:a001";
            serial = "0123456789";
            name = "Gadget USB HUB";
            hash = "xjXHvDqWp9+XHZNBOoeHIsqbOf+AVCIVKjAgkDeY75Q=";
            parent-hash = "jEP/6WzviqdJ5VSeTUY8PatCNBKeaREvo2OqdplND/o=";
            interfaces = [ "09:00:00" ];
            connect-type = "hardwired";
          }
        ];
      };
    };
  };
}
