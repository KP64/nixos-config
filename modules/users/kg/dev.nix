{
  den.aspects.kg.provides.to-hosts.nixos =
    {
      host,
      config,
      lib,
      ...
    }:
    lib.optionalAttrs (!host.isServer) {
      services.udev.extraRules = builtins.readFile ./69-probe-rs.rules;
      users = {
        groups.plugdev = { };
        users.kg.extraGroups = [ config.users.groups.plugdev.name ];
      };
    };
}
