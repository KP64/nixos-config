{
  den.default =
    let
      # WARNING: Only change this when absolutely sure it is fine.
      stateVersion = "27.05";
    in
    {
      nixos.system = { inherit stateVersion; };
      homeManager.home = { inherit stateVersion; };
    };
}
