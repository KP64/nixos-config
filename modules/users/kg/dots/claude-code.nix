{ den, inputs, ... }:
let
  github = owner: repo: {
    type = "github";
    inherit owner repo;
    flake = false;
  };
in
{
  flake-file.inputs = {
    claude-plugins-official = github "anthropics" "claude-plugins-official";
    ponytail = github "DietrichGebert" "ponytail";
    andrej-karpathy-skills = github "multica-ai" "andrej-karpathy-skills";
    superpowers = github "obra" "superpowers";
    caveman = github "JuliusBrussee" "caveman";
    avoid-ai-writing = github "conorbronsdon" "avoid-ai-writing";
    cc-safety-net = github "kenryu42" "cc-safety-net";
  };

  den.aspects.kg = {
    includes = [ (den.batteries.unfree [ "claude-code" ]) ];

    homeManager = { lib, pkgs, ... }: {
      programs = {
        mcp = {
          enable = true;
          servers.nushell = {
            enabled = true;
            command = lib.getExe pkgs.nushell;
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

          settings = {
            model = "claude-opus-5-5";
            theme = "dark-ansi";
            outputStyle = "Concise";

            effortLevel = "max";

            enabledPlugins = {
              "claude-code-setup@official" = true;
              "code-simplifier@official" = true;
              "claude-security@official" = true;
              "andrej-karpathy-skills@karpathy-skills" = true;
              "ponytail@ponytail" = true;
              "avoid-ai-writing@avoid-ai-writing" = true;
              "fact-check@avoid-ai-writing" = true;
            };

            attribution = {
              commit = "";
              pr = "";
              sessionUrl = false;
            };
          };

          rules = { };
          agents = { };
          plugins = {
            inherit (inputs)
              superpowers
              caveman
              cc-safety-net
              ;
          };
          marketplaces = {
            # "claude-plugins-official" is reserved for the built-in remote one.
            official = inputs.claude-plugins-official;
            karpathy-skills = inputs.andrej-karpathy-skills;
            inherit (inputs) avoid-ai-writing ponytail;
          };
        };
      };
    };
  };
}
