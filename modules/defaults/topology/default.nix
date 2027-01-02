{
  inputs,
  config,
  lib,
  ...
}:
let
  cfg = config.topology;
in
{
  imports = [ inputs.nix-topology.flakeModule ];

  options.topology = {
    modules = lib.mkOption {
      type = with lib.types; listOf deferredModule;
      default = [ ];
      description = ''
        Topology modules. The single source of truth for networks, nodes, interfaces and addresses.
        Hosts configure their networking from these.
      '';
    };

    config = lib.mkOption {
      type = lib.types.raw;
      readOnly = true;
      # The rendered topology is built from the NixOS configurations, so hosts reading it would recurse infinitely.
      default =
        (import inputs.nix-topology {
          # Only the data is read, nothing gets rendered.
          pkgs = { inherit lib; };
          inherit (cfg) modules;
        }).config;
      description = "The topology modules evaluated without any NixOS configuration. Hosts read their networking from this.";
    };
  };

  config = {
    flake-file.inputs.nix-topology = {
      type = "github";
      owner = "oddlama";
      repo = "nix-topology";
      inputs = {
        flake-parts.follows = "flake-parts";
        nixpkgs.follows = "nixpkgs";
      };
    };

    topology.modules = [ (import ./_network.nix config.lib.flake.network) ];

    perSystem.topology.modules = cfg.modules;

    den.default.nixos = {
      imports = [ inputs.nix-topology.nixosModules.default ];
      topology = {
        self.services.openssh.hidden = false;
        # Interfaces come from topology.modules, the hosts' systemd-networkd config is generated from them.
        extractors.systemd-network.enable = false;
      };
    };
  };
}
