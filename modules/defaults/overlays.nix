{ den, ... }: {
  den = {
    attributes.nixpkgs-overlays.description = "nixpkgs overlays collected from aspects";

    policies.project-user-overlays =
      _:
      let
        inherit (den.lib.policy) pipe;
      in
      [ (pipe.from "nixpkgs-overlays" [ pipe.expose ]) ];
    schema.user.includes = [ den.policies.project-user-overlays ];

    default = {
      os = { nixpkgs-overlays, lib, ... }: { nixpkgs.overlays = lib.unique nixpkgs-overlays; };
      homeManager =
        {
          osConfig ? null,
          nixpkgs-overlays,
          lib,
          ...
        }:
        lib.mkIf (osConfig == null) { nixpkgs.overlays = lib.unique nixpkgs-overlays; };
    };
  };
}
