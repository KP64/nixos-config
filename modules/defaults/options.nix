{ lib, ... }: {
  den.schema.host.options = {
    isUsedInteractively = lib.mkEnableOption "Machine is interactively used";
    isGraphical = lib.mkEnableOption "Machine can run Graphical applications";
    isServer = lib.mkOption {
      readOnly = true;
      type = lib.types.bool;
      example = true;
      description = "Whether the machine is a Server";
    };
  };
}
