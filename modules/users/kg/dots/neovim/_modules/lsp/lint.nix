{
  plugins.lint = {
    enable = true;
    lintersByFt = {
      ".*/.github/workflows/.*%.yml" = [
        "actionlint"
        "zizmor"
      ];
      sh = [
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
      toml = [ "tombi" ];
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
