{
  plugins.lspconfig.enable = true;

  lsp =
    let
      enableAsFallback = {
        enable = true;
        # NOTE: Reduces closure size. Devshells should just install them.
        package = null;
        packageFallback = true;
      };
    in
    {
      inlayHints.enable = true;
      servers = {
        bashls = enableAsFallback;
        clangd = enableAsFallback;
        jdtls = enableAsFallback;
        just = enableAsFallback;
        lua_ls = enableAsFallback;
        nil_ls = enableAsFallback;
        nushell = enableAsFallback;
        qmlls = enableAsFallback;
        ruff = enableAsFallback;
        rust_analyzer = enableAsFallback;
        statix = enableAsFallback;
        tombi = enableAsFallback;
        typos_lsp = enableAsFallback;
        tinymist = enableAsFallback // {
          config.formatterMode = "typstyle";
        };
      };
    };
}
