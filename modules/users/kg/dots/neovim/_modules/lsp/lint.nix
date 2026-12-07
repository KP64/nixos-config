{
  plugins.lint = {
    enable = true;
    # Devshells should install them!
    autoInstall.enable = false;
    lintersByFt = {
      ".*/.github/workflows/.*%.yml" = [
        "actionlint"
        "zizmor"
      ];

      sh = [
        # TODO: Check bash stuff
        "bash"
        "checkbashisms"

        "shellcheck"
      ];
      make = [ "checkmake" ];
      java = [ "checkstyle" ];
      tex = [
        "chktex"
        "lacheck"
      ];
      env = [ "dotenv_linter" ];
      cpp = [
        "clangtidy"
        "cppcheck"
        "cpplint"
      ];
      editorconfig = [ "editorconfig-checker" ];
      go = [
        "fieldalignment"
        "golangcilint"
        "revive"
      ];
      dockerfile = [
        "droast"
        "hadolint"
      ];
      html = [ "htmlhint" ];
      rust = [ "clippy" ];
      nix = [
        "nix"
        "deadnix"
        "statix"
      ];
      tf = [ "tofu" ];
      python = [
        "ruff"
        "mypy"
      ];
      markdown = [
        "mado"
        "markdownlint"
        "markdownlint-cli2"
        "rumdl"
      ];
    };
  };
}
