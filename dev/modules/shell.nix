{
  perSystem =
    {
      lib,
      pkgs,
      inputs',
      ...
    }:
    {
      devShells.default = pkgs.mkShell {
        name = "config";

        packages =
          let
            writeCustomScript =
              name: packages:
              let
                prefixPath = packages: {
                  makeWrapperArgs = lib.optionals (packages != [ ]) [
                    "--prefix"
                    "PATH"
                    ":"
                    (lib.makeBinPath packages)
                  ];
                };
              in
              pkgs.writers.writeNuBin name (prefixPath packages) (builtins.readFile ../scripts/${name}.nu);
          in
          (with pkgs; [
            nil
            yaml-language-server
            vscode-json-languageserver
            nixfmt-rs

            sops
            nixos-rebuild-ng

            mado
            markdownlint-cli
            markdownlint-cli2
            rumdl

            deadnix
            statix
            checkbashisms
            shellcheck

            nix-init
            nix-melt
            rom
          ])
          ++ [
            (writeCustomScript "topo" (
              with pkgs;
              [
                rom
                kitty
              ]
            ))
            (writeCustomScript "upin" (
              with pkgs;
              [
                nixVersions.latest
                gum
              ]
            ))
            (writeCustomScript "minecraft" [
              pkgs.tmux
              inputs'.nix-minecraft.packages.nix-modrinth-prefetch
            ])
          ];
      };
    };
}
