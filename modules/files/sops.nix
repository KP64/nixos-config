{
  config,
  den,
  lib,
  ...
}:
let
  inherit (config.lib.flake.util) adminUsers hostsWith getRelativePathMaybe;
  inherit (config.flake) nixosConfigurations homeConfigurations;

  # Paths may not exist yet, so that new secret files can be created with `sops`.
  sopsFiles =
    secrets:
    secrets
    |> builtins.attrValues
    |> map (secret: getRelativePathMaybe secret.sopsFile)
    |> lib.unique;

  # { <path> = [ <recipient> ]; } for every file the secrets use.
  toRecipients = secrets: recipients: lib.genAttrs (sopsFiles secrets) (_: recipients);

  userRecipients =
    user: user.yubikeys |> builtins.filter (yubi: yubi.age != null) |> map (yubi: yubi.age.recipient);

  # Hosts without a key are skipped; building them fails via an assertion in modules/defaults/sops.nix.
  hostRecipients =
    host:
    let
      file = ../hosts/${host.name}/age.pub;
    in
    lib.optional (builtins.pathExists file)
    <| lib.trim
    <| builtins.readFile
    <| file;

  # One { <path> = [ <recipient> ]; } set per configuration.
  systemRecipients =
    hostsWith (host: nixosConfigurations ? ${host.name})
    |> map (
      host:
      toRecipients nixosConfigurations.${host.name}.config.sops.secrets (
        hostRecipients host ++ builtins.concatMap userRecipients (adminUsers host)
      )
    );

  homeRecipients =
    nixosConfigurations
    |> builtins.attrValues
    |> builtins.concatMap (nixos: builtins.attrValues nixos.config.home-manager.users)
    |> (homes: homes ++ (map (home: home.config) <| builtins.attrValues <| homeConfigurations))
    |> map (home: den.users.${home.home.username} |> userRecipients |> toRecipients home.sops.secrets);

  # Merge the per-configuration sets and turn each file into a sops creation rule.
  creationRules =
    systemRecipients ++ homeRecipients
    |> builtins.zipAttrsWith (
      _: lists:
      lists
      |> builtins.concatLists
      |> lib.unique
      |> lib.naturalSort
    )
    |> lib.mapAttrsToList (
      path: age: {
        path_regex = "^${lib.escapeRegex path}$";
        key_groups = [ { inherit age; } ];
      }
    );
in
{
  perSystem =
    { system, pkgs, ... }:
    let
      file = ".sops.yaml";
      yaml = (pkgs.formats.yaml_1_2 { }).generate file { creation_rules = creationRules; };
    in
    {
      files.file.${file}.source = pkgs.runCommand "formatted-${file}" { } ''
        {
          echo "# DO-NOT-EDIT. This file is generated using the files project."
          cat ${yaml}
        } > ${file}

        ${lib.getExe config.flake.formatter.${system}} --no-cache --tree-root-file ${file}

        cat ${file} > "$out"
      '';
    };
}
