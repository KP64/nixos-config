{
  den = {
    schema.host = { lib, ... }: {
      options.usbguardCfg = lib.mkOption {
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
    };

    default.nixos =
      {
        host,
        config,
        lib,
        ...
      }:
      let
        adminYubikeyUSBGuardRules =
          host.users
          |> builtins.attrValues
          |> builtins.filter (user: user.isAdmin)
          |> builtins.concatMap (user: user.yubikeys)
          |> map (
            key:
            ''allow id ${key.vendorID}:${key.modelID} serial "" name "${key.usbguard.name}" hash "${key.usbguard.hash}" with-interface equals-ordered { ${toString key.interfaces} } with-connect-type "hotplug"''
          );

        hostRules =
          host.usbguardCfg
          |> map (device: [ "allow" ] ++ (device |> builtins.attrValues |> builtins.filter (v: v != null)))
          |> map toString
          |> lib.concatLines;
      in
      lib.mkIf (host.usbguardCfg != [ ]) {
        services.usbguard = {
          enable = true;
          IPCAllowedGroups = [ config.users.groups.wheel.name ];

          # NOTE: Port numbering is unstable/inconsistent on most devices each boot.
          deviceRulesWithPort = false;
          implicitPolicyTarget = "reject";
          presentControllerPolicy = "apply-policy";
          restoreControllerDeviceState = true;

          rules = hostRules + (lib.concatLines adminYubikeyUSBGuardRules);
        };
      };
  };
}
