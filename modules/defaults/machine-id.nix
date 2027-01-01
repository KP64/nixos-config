{ den, ... }: {
  # Servers keep their machine-id: journald stores logs per ID and networkd derives DUIDs and bridge MACs from it.
  # Other hosts get a new one every boot from the empty read-only placeholder of the immutable /etc.
  den.default.nixos =
    { host, lib, ... }:
    let
      machineId = "/sysroot${
        if host.hasAspect den.aspects.impermanence then
          "${host.settings.impermanence.path}/etc/machine-id"
        else
          "/var/lib/machine-id"
      }";
    in
    lib.optionalAttrs host.isServer {
      # Mounted before switch-root: PID1 binds a transient ID over the placeholder at startup,
      # and a later bind mount would land on top of that.
      # "uninitialized" makes the first boot generate an ID that systemd-machine-id-commit writes through.
      boot.initrd.systemd = {
        services.seed-machine-id = {
          description = "Seed the persistent machine-id";
          unitConfig = {
            DefaultDependencies = false;
            RequiresMountsFor = machineId;
            ConditionPathExists = "!${machineId}";
          };
          serviceConfig.Type = "oneshot";
          script = ''
            mkdir --parents ${dirOf machineId}
            echo uninitialized > ${machineId}
          '';
        };
        mounts = [
          {
            what = machineId;
            where = "/sysroot/etc/machine-id";
            type = "none";
            options = "bind";
            unitConfig = {
              DefaultDependencies = false;
              RequiresMountsFor = [
                "/sysroot/etc"
                machineId
              ];
            };
            requires = [ "seed-machine-id.service" ];
            after = [ "seed-machine-id.service" ];
            requiredBy = [ "initrd-fs.target" ];
            before = [ "initrd-fs.target" ];
          }
        ];
      };
    };
}
