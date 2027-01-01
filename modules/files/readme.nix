{ config, self, ... }: {
  perSystem =
    {
      system,
      lib,
      pkgs,
      ...
    }:
    let
      file = "README.md";
      inherit (config.lib.flake.util) getRelativePath;

      hostCfgs =
        config.flake.nixosConfigurations
        |> builtins.attrValues
        |> map (
          host:
          let
            counts =
              host.config.hardware.facter.report.hardware.cpu
              |> builtins.groupBy (cpu: cpu.model_name or cpu.vendor_name)
              |> builtins.mapAttrs (_: builtins.length);
          in
          {
            name = host.config.networking.hostName;
            arch = host.config.hardware.facter.report.system;
            cpu =
              counts
              |> builtins.mapAttrs (cpu: num: if num == 1 then cpu else "${toString num}x${cpu}")
              |> builtins.attrValues
              |> builtins.concatStringsSep ", ";
          }
        );

      headers = [
        "Name"
        "CPU"
        "Arch"
      ];
      mkCfgHosts =
        let
          transpose =
            lists:
            lib.optionals (lists != [ ] && builtins.head lists != [ ]) (
              [ (map builtins.head lists) ] ++ transpose (map builtins.tail lists)
            );
          columns = lib.forEach headers (
            def:
            let
              values =
                hostCfgs
                |> map (infos: infos.${lib.toLower def})
                |> map (h: if def == "Name" then "[${h}](${getRelativePath "${self}/modules/hosts/${h}"})" else h);

              maxLen = builtins.foldl' (x: y: if x > y then x else y) 0 (
                [ (builtins.stringLength def) ] ++ map builtins.stringLength values
              );

              pad = len: ch: ch |> lib.replicate (maxLen - len) |> lib.concatStrings;

              cell = s: " ${s}${pad (builtins.stringLength s) " "} ";
            in
            [
              (cell def)
              " :${pad 2 "-"}: "
            ]
            ++ map cell values
          );

          rows = transpose columns;
        in
        lib.concatMapStringsSep "\n" (row: "|${builtins.concatStringsSep "|" row}|") rows;

      readme = # html
        ''
          # Nix Config

          <div align="center">

          ![GitHub Repo stars](https://img.shields.io/github/stars/KP64/nixos-config?style=for-the-badge&logo=starship&logoColor=%23cad3f5&labelColor=%23181825&color=%2311111B)
          ![Static Badge](https://img.shields.io/badge/nixos-unstable-blue?style=for-the-badge&logo=nixos&logoColor=%23cad3f5&labelColor=%23181825&color=%2311111B)
          ![Static Badge](https://img.shields.io/badge/unlicense-%2311111b?style=for-the-badge&logo=unlicense&logoColor=%23cdd6f4&labelColor=%23181825)

          </div>

          <p align="center">NixOS since April 2024 • Arch since June 2025</p>

          ## 📝 About

          A wannabe size fits it all NixOS Configuration using flakes.
          It is encouraged to try, modify and break it all you like!
          Don't believe me? Look at the ["License"](${
            # Makes sure the License file exists and is consistent.
            # Edge case: file has "-" in the name.
            let
              name = "UNLICENSE";
            in
            builtins.path {
              inherit name;
              path = "${self}/${name}";
              recursive = false;
              sha256 = "sha256-tQZYOMusRS38hVum5uAxSBrSxoQG9w0h6tkyE3RlPmw=";
            }
            |> baseNameOf
            |> lib.splitString "-"
            |> lib.last
          }) :D

          ## Hosts

          ${mkCfgHosts}

          > [!Note]
          > Some hosts like `sindbad` are not NixOS and therefore not added here.
          > The users on these hosts are managed via standalone Home-Manager.

          ## Gallery

          <details open>
            <summary>Catppuccin</summary>
            <img alt="Terminal" src="${getRelativePath "${self}/assets/gallery/catppuccin/terminal.png"}" />
            <img alt="Idle" src="${getRelativePath "${self}/assets/gallery/catppuccin/idle.png"}" />
            <img alt="Firefox" src="${getRelativePath "${self}/assets/gallery/catppuccin/firefox.png"}" />
          </details>

          ## 🌐 Network Topology

          ![Main](${getRelativePath "${self}/assets/topology/main.svg"})

          ![Net](${getRelativePath "${self}/assets/topology/network.svg"})
        '';
    in
    {
      files.file.${file}.source = pkgs.runCommand "formatted-${file}" { } ''
        cat > ${file} <<'EOF'
        ${readme}
        EOF

        ${lib.getExe config.flake.formatter.${system}} --no-cache --tree-root-file ${file}

        cat ${file} > "$out"
      '';
    };
}
