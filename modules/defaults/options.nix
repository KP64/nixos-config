{ lib, ... }:
let
  mkOpt =
    desc:
    lib.mkOption {
      readOnly = true;
      type = lib.types.bool;
      example = true;
      description = "Whether the machine ${desc}.";
    };
in
{
  den.schema.host.options = {
    isGraphical = mkOpt "can run Graphical applications";
    isServer = mkOpt "is a Server";
    isGamingCapable = mkOpt "can run Games";
    isConfigBuilder = mkOpt "is powerful enough to build the whole config";
    ipv6Token = lib.mkOption {
      default = null;
      type = lib.types.nullOr lib.types.nonEmptyStr;
      example = "220";
      description = "Static IPv6 interface identifier, appended to every prefix the router advertises.";
    };
  };
}
