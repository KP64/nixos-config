toplevel@{ den, ... }:
{
  den.default.nixos =
    {
      host,
      config,
      lib,
      ...
    }:
    let
      adminYubikeyUSBGuardRules =
        host
        |> toplevel.config.lib.flake.util.adminUsers
        |> builtins.concatMap (user: user.yubikeys)
        |> map (
          key:
          let
            # NOTE: Raspberry pis don't support ACPI so they can't know how the yubikey is connected.
            connectType = if host.hasAspect den.aspects.rpi then "unknown" else "hotplug";
          in
          ''allow id ${key.vendorID}:${key.modelID} serial "" name "${key.usbguard.name}" hash "${key.usbguard.hash}" with-interface equals-ordered { ${toString key.interfaces} } with-connect-type "${connectType}"''
        );

      allowRules =
        config.services.usbguard.allowedDevices
        |> map (device: [ "allow" ] ++ (device |> builtins.attrValues |> builtins.filter (v: v != null)))
        |> map toString
        |> lib.concatLines;
    in
    {
      options.services.usbguard.allowedDevices = lib.mkOption {
        default = [ ];
        type =
          let
            inherit (lib) types;
          in
          types.listOf (
            types.submodule {
              options =
                let
                  hashType = types.strMatching ".{44}";
                in
                {
                  id = lib.mkOption {
                    type = types.strMatching ".{4}:.{4}";
                    apply = i: "id ${i}";
                  };
                  serial = lib.mkOption {
                    type = types.str;
                    apply = s: ''serial "${s}"'';
                  };
                  name = lib.mkOption {
                    type = types.str;
                    apply = n: ''name "${n}"'';
                  };
                  hash = lib.mkOption {
                    type = hashType;
                    apply = h: ''hash "${h}"'';
                  };
                  parent-hash = lib.mkOption {
                    default = null;
                    type = types.nullOr hashType;
                    apply = ph: if ph == null then null else ''parent-hash "${ph}"'';
                  };
                  interfaces = lib.mkOption {
                    type = types.nonEmptyListOf (types.strMatching ".{2}:.{2}:.{2}");
                    apply =
                      i:
                      "with-interface ${
                        if (builtins.length i == 1) then (builtins.head i) else "equals-ordered { ${toString i} }"
                      }";
                  };
                  connect-type = lib.mkOption {
                    type = types.enum [
                      ""
                      "hardwired"
                      "hotplug"
                      "unknown"
                    ];
                    apply = c: ''with-connect-type "${c}"'';
                  };
                };
            }
          );
      };
      config = {
        assertions = [
          {
            assertion =
              config.services.usbguard.enable
              -> builtins.any (d: lib.hasInfix "09:00:" d.interfaces) config.services.usbguard.allowedDevices;
            message = "You have to whitelist at least the USB controllers of the device.";
          }
        ];
        services.usbguard = {
          enable = host.isServer;
          IPCAllowedGroups = [ config.users.groups.wheel.name ];

          # NOTE: Port numbering is unstable/inconsistent on most devices each boot.
          deviceRulesWithPort = false;
          implicitPolicyTarget = "reject";
          presentControllerPolicy = "apply-policy";
          restoreControllerDeviceState = true;

          rules = allowRules + (lib.concatLines adminYubikeyUSBGuardRules);
        };
      };
    };
}
