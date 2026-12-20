{ inputs, ... }: {
  den.aspects.kg.homeManager = { host, config, ... }: {
    imports = [ inputs.nixvim.homeModules.nixvim ];

    programs.nixvim = {
      enable = !host.isServer;
      defaultEditor = true;
      vimdiffAlias = true;

      nixpkgs.useGlobalPackages = true;

      imports = [ (inputs.import-tree ./_modules) ];

      colorschemes.catppuccin = {
        enable = true;
        lazyLoad.enable = true;
      };

      keymaps = [
        {
          action = config.lib.nixvim.mkRaw ''
            function()
              vim.cmd("enew")
              vim.bo.buftype = "nofile"
              vim.bo.bufhidden = "hide"
              vim.bo.swapfile = false
            end
          '';
          key = "<leader>sp";
          options.desc = "Scratchpad";
        }
      ];
    };
  };
}
