{ den, inputs, ... }: {
  flake-file.inputs =
    builtins.mapAttrs
      (repo: owner: {
        type = "github";
        inherit repo owner;
        flake = false;
      })
      {
        claude-plugins-official = "anthropics";
        ponytail = "DietrichGebert";
        superpowers = "obra";
        caveman = "JuliusBrussee";
        avoid-ai-writing = "conorbronsdon";
        # avoid-ai-writing lists fact-check as a remote GitHub source; pin it so Claude Code never clones it.
        fact-check = "conorbronsdon";
        cc-safety-net = "kenryu42";
        kicad-happy = "aklofas";
      };

  den.aspects.kg = { lib, ... }: {
    includes = [ (den.batteries.unfree [ "claude-code" ]) ];

    persistHome = { config, ... }: {
      directories = lib.optional config.programs.claude-code.enable config.programs.claude-code.configDir;
    };

    homeManager =
      { host, pkgs, ... }:
      let
        nushell = lib.getExe pkgs.nushell;
      in
      lib.optionalAttrs (!host.isServer) {
        programs = {
          mcp = {
            enable = true;
            servers = {
              nushell = {
                enabled = true;
                command = nushell;
                args = [ "--mcp" ];
              };
              nixos.command = lib.getExe pkgs.mcp-nixos;
              mcp_k8s.command = lib.getExe pkgs.mcp-k8s-go;
            };
          };

          claude-code = {
            enable = true;
            enableMcpIntegration = true;

            # Plugin hooks/skills shell out to node; the sandbox needs bubblewrap and socat.
            package = pkgs.claude-code.overrideAttrs (old: {
              postInstall = (old.postInstall or "") + ''
                wrapProgram $out/bin/claude --prefix PATH : ${
                  lib.makeBinPath (
                    with pkgs;
                    [
                      nodejs
                      bubblewrap
                      socat
                    ]
                  )
                }
              '';
            });

            lspServers.nushell = {
              command = nushell;
              args = [ "--lsp" ];
              extensionToLanguage.".nu" = "nushell";
            };

            settings = {
              model = "claude-opus-5-5";
              theme = "dark-ansi";
              outputStyle = "Concise";
              cleanupPeriodDays = 7;
              preferredNotifChannel = "notifications_disabled";
              agentPushNotifEnabled = false;
              inputNeededNotifEnabled = false;

              sandbox = {
                enabled = true;
                failIfUnavailable = true;
                allowUnsandboxedCommands = false;
                autoAllowBashIfSandboxed = true;
                credentials.preset = "standard";
              };

              permissions = {
                disableBypassPermissionsMode = "disable";
                blockWritesOutsideWorkingDirectories = true;
                # These MCP tools run outside the sandbox and Bash rules; the k8s ones act on the live cluster.
                ask = [
                  "mcp__plugin_hm_nushell__evaluate"
                  "mcp__plugin_hm_mcp_k8s__apply-k8s-resource"
                  "mcp__plugin_hm_mcp_k8s__k8s-pod-exec"
                ];
                deny = [
                  "Read(~/.ssh/**)"
                  "Read(~/.gnupg/**)"
                  "Read(~/.config/sops/**)"
                  "Read(//run/secrets/**)"
                  # Planted .git hooks/config would run unsandboxed on the next git call; Claude can't commit.
                  # Blocks the file tools and, via sandbox denyWrite, Bash; other repos' .git is outside the writable cwd.
                  "Edit(.git/**)"
                ];
              };

              env = {
                CLAUDE_CODE_SUBPROCESS_ENV_SCRUB = "1";
                CLAUDE_CODE_DISABLE_FEEDBACK_SURVEY = lib.boolToString true;
                DISABLE_FEEDBACK_COMMAND = lib.boolToString true;
                DISABLE_NON_ESSENTIAL_MODEL_CALLS = lib.boolToString true;
                CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC = lib.boolToString true;
              };

              enabledPlugins = {
                "avoid-ai-writing@avoid-ai-writing" = true;
                "caveman@caveman" = true;
                "fact-check@fact-check" = true;
                "ponytail@ponytail" = true;
              };

              attribution = {
                commit = "";
                pr = "";
                sessionUrl = false;
              };
            };

            plugins = { inherit (inputs) cc-safety-net; };
            marketplaces = {
              # "claude-plugins-official" is reserved for the built-in remote one.
              official = inputs.claude-plugins-official;
              inherit (inputs)
                avoid-ai-writing
                caveman
                fact-check
                kicad-happy
                ponytail
                superpowers
                ;
            };
          };
        };
      };
  };
}
