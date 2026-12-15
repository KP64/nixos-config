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
  };
}
