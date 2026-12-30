toplevel@{ inputs, ... }:
{
  imports = [ inputs.treefmt-nix.flakeModule ];

  perSystem =
    { lib, pkgs, ... }:
    let
      tomlFormat = pkgs.formats.toml { };

      inherit (toplevel.config.lib.flake.util) getRelativePath;

      getConfigs = configurations: configurations |> builtins.attrValues |> map (c: c.config);
      nixosConfigs = getConfigs toplevel.config.flake.nixosConfigurations;
      hmConfigs =
        getConfigs toplevel.config.flake.homeConfigurations
        ++ builtins.concatMap (c: builtins.attrValues c.home-manager.users) nixosConfigs;

      sopsFiles =
        nixosConfigs ++ hmConfigs
        |> builtins.concatMap (c: builtins.attrValues c.sops.secrets)
        |> map (secret: secret.sopsFile)
        |> lib.unique
        |> builtins.filter builtins.pathExists
        |> map getRelativePath;

      facterFiles =
        nixosConfigs
        |> map (c: c.hardware.facter.reportPath)
        |> builtins.filter (p: p != null)
        |> map getRelativePath;
    in
    {
      treefmt = {
        settings = {
          global.excludes = [
            # NOTE: Ignores udev rule files
            "*.rules"
          ]
          ++ sopsFiles;
          formatter = {
            svg-optimizer =
              let
                filetype = "svg";
              in
              {
                includes = [ "*.${filetype}" ];
                command =
                  pkgs.writers.writeNuBin "${filetype}-optimizer" # nu
                    ''
                      def main [...files: string]: nothing -> nothing {
                          for file in $files {
                              let tmp = mktemp --suffix .${filetype}

                              ${lib.getExe pkgs.scour} --enable-viewboxing -i $file -o $tmp
                              ${lib.getExe pkgs.svgo} --multipass -i $tmp -o $tmp

                              let is_changed = (${lib.getExe' pkgs.uutils-diffutils "cmp"} $file $tmp | complete | get exit_code) != 0
                              if $is_changed {
                                  mv --force $tmp $file
                              }
                              rm --force --permanent $tmp
                          }
                      }
                    '';
              };
            # TODO: Remove once nufmt is back in treefmt-nix
            #        - https://github.com/numtide/treefmt-nix/pull/489
            #        - https://github.com/numtide/treefmt-nix/pull/510
            #        - https://github.com/numtide/treefmt-nix/pull/554
            nufmt = {
              command = pkgs.nufmt;
              includes = [ "*.nu" ];
            };
          };
        };
        programs = {
          # ❄️ Nix
          deadnix.enable = true;
          statix.enable = true;
          nixfmt = {
            enable = true;
            package = pkgs.nixfmt-rs;
            strict = true;
          };

          # 🖼️ PNG
          oxipng = {
            enable = true;
            opt = "max";
            strip = "safe";
          };

          # 🐚 Shell
          shfmt = {
            enable = true;
            simplify = true;
          };
          shellcheck = {
            enable = true;
            extra-checks = [ "all" ];
          };

          # 🪐 Lua
          stylua = {
            enable = true;
            settings.sort_requires.enabled = true;
          };

          # JSON
          json-sort.enable = true;

          # Multiple
          prettier.enable = true;
          typos = {
            enable = true;
            # NOTE: This prevents easily unnoticeable changes of false positives
            autoFix = false;
            sort = true;
            isolated = true;
            configFile = toString (
              tomlFormat.generate "typos" {
                files.extend-exclude = facterFiles;
                default = {
                  extend-words = lib.flip lib.genAttrs (w: w) [
                    "enew"
                    "facter"
                    "noice"
                  ];
                  extend-ignore-identifiers-re = [ "age*" ];
                };
              }
            );
          };
        };
      };
    };
}
