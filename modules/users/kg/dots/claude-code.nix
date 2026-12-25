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
        andrej-karpathy-skills = "multica-ai";
        superpowers = "obra";
        caveman = "JuliusBrussee";
        avoid-ai-writing = "conorbronsdon";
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
            servers.nushell = {
              enabled = true;
              command = nushell;
              args = [ "--mcp" ];
            };
          };

          claude-code = {
            enable = true;
            enableMcpIntegration = true;

            # Plugin hooks/skills shell out to node.
            package = pkgs.claude-code.overrideAttrs (old: {
              postInstall = (old.postInstall or "") + ''
                wrapProgram $out/bin/claude --prefix PATH : ${lib.makeBinPath [ pkgs.nodejs ]}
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

              enabledPlugins = {
                "claude-code-setup@official" = true;
                "code-simplifier@official" = true;
                "claude-security@official" = true;
                "andrej-karpathy-skills@karpathy-skills" = true;
                "ponytail@ponytail" = true;
                "avoid-ai-writing@avoid-ai-writing" = true;
                "fact-check@avoid-ai-writing" = true;
                "kicad-happy@kicad-happy" = true;
                "caveman@caveman" = true;
                "superpowers@superpowers" = true;
              };

              attribution = {
                commit = "";
                pr = "";
                sessionUrl = false;
              };
            };

            rules = { };
            agents = { };
            plugins = { inherit (inputs) cc-safety-net; };
            marketplaces = {
              # "claude-plugins-official" is reserved for the built-in remote one.
              official = inputs.claude-plugins-official;
              karpathy-skills = inputs.andrej-karpathy-skills;
              inherit (inputs)
                avoid-ai-writing
                caveman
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
