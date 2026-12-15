{
  plugins.conform-nvim = {
    enable = true;
    lazyLoad.settings = {
      cmd = [ "ConformInfo" ];
      event = [ "BufWritePre" ];
    };
    settings = {
      format_on_save.timeoutMs = 500;
      formatters_by_ft = {
        html = [ "prettier" ];
        css = [ "prettier" ];
        javascript = [ "prettier" ];
        typescript = [ "prettier" ];
        markdown = [ "prettier" ];
        sh = [
          "shellcheck"
          "shfmt"
        ];
        tex = [ "tex-fmt" ];
        java = [ "google-java-format" ];
        lua = [ "stylua" ];
        python = [ "ruff" ];
        rust = [ "rustfmt" ];
        just = [ "just" ];
        nix = [ "nixfmt" ];
        toml = [ "taplo" ];
        typst = [ "typstyle" ];
      };
    };
  };

  keymaps =
    map
      ({ mode, desc }: {
        inherit mode;
        key = "<leader>cf";
        action = "<cmd>lua require('conform').format { async = true }<cr>";
        options = {
          silent = true;
          inherit desc;
        };
      })
      [
        {
          mode = "n";
          desc = "Format Buffer";
        }
        {
          mode = "v";
          desc = "Format Lines";
        }
      ];
}
