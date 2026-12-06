{
  den.aspects.kg.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.nvtop ];
    programs = {
      bottom.enable = true;
      btop = {
        enable = true;
        settings = {
          vim_keys = true;
          update_ms = 1000;
        };
      };
    };
  };
}
