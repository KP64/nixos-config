# DO-NOT-EDIT. This file was auto-generated using github:denful/flake-file.
# Use `nix run .#write-flake` to regenerate it.
{
  description = "KP64's Overengineered Nix Flake";

  outputs = inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);

  nixConfig = {
    accept-flake-config = true;
    auto-optimise-store = true;
    experimental-features = [
      "flakes"
      "nix-command"
      "pipe-operators"
    ];
    extra-substituters = [ "https://catppuccin.cachix.org" ];
    extra-trusted-public-keys = [
      "catppuccin.cachix.org-1:noG/4HkbhJb+lUAdKrph6LaozJvAeEEZj4N732IysmU="
    ];
    fsync-store-paths = true;
    lint-absolute-path-literals = "warn";
    lint-short-path-literals = "fatal";
    lint-url-literals = "fatal";
    preallocate-contents = true;
    substituters = [
      "https://cache.nixos-cuda.org"
      "https://cache.nixos.org/"
      "https://nix-community.cachix.org"
      "https://nixos-raspberrypi.cachix.org"
    ];
    sync-before-registering = true;
    trusted-public-keys = [
      "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "nixos-raspberrypi.cachix.org-1:4iMO9LXa8BqhU+Rpg6LQKiGa2lsNh/j2oiYLNOQ5sPI="
    ];
    use-xdg-base-directories = true;
  };

  inputs = {
    andrej-karpathy-skills = {
      type = "github";
      owner = "multica-ai";
      repo = "andrej-karpathy-skills";
      flake = false;
    };
    avoid-ai-writing = {
      type = "github";
      owner = "conorbronsdon";
      repo = "avoid-ai-writing";
      flake = false;
    };
    bedrock-on-linux = {
      url = "github:Wyze3306/BedrockOnLinux";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    better-fox = {
      type = "github";
      owner = "yokoffing";
      repo = "Betterfox";
      flake = false;
    };
    catppuccin = {
      type = "github";
      owner = "catppuccin";
      repo = "nix";
    };
    caveman = {
      type = "github";
      owner = "JuliusBrussee";
      repo = "caveman";
      flake = false;
    };
    cc-safety-net = {
      type = "github";
      owner = "kenryu42";
      repo = "cc-safety-net";
      flake = false;
    };
    claude-plugins-official = {
      type = "github";
      owner = "anthropics";
      repo = "claude-plugins-official";
      flake = false;
    };
    den = {
      type = "github";
      owner = "denful";
      repo = "den";
    };
    disko = {
      type = "github";
      owner = "nix-community";
      repo = "disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    fact-check = {
      type = "github";
      owner = "conorbronsdon";
      repo = "fact-check";
      flake = false;
    };
    files = {
      type = "github";
      owner = "mightyiam";
      repo = "files";
      inputs = {
        flake-parts.follows = "flake-parts";
        import-tree.follows = "import-tree";
        make-shell.inputs.flake-compat.follows = "";
        nixpkgs.follows = "nixpkgs";
      };
    };
    flake-file = {
      type = "github";
      owner = "denful";
      repo = "flake-file";
    };
    flake-parts = {
      type = "github";
      owner = "hercules-ci";
      repo = "flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    home-manager = {
      type = "github";
      owner = "nix-community";
      repo = "home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    impermanence = {
      type = "github";
      owner = "Pablito2020";
      repo = "impermanence";
      inputs = {
        home-manager.follows = "";
        nixpkgs.follows = "nixpkgs";
      };
    };
    import-tree = {
      type = "github";
      owner = "denful";
      repo = "import-tree";
    };
    kicad-happy = {
      type = "github";
      owner = "aklofas";
      repo = "kicad-happy";
      flake = false;
    };
    lanzaboote = {
      type = "github";
      owner = "nix-community";
      repo = "lanzaboote";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        pre-commit.follows = "";
      };
    };
    musnix = {
      type = "github";
      owner = "musnix";
      repo = "musnix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database = {
      type = "github";
      owner = "nix-community";
      repo = "nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-invisible = {
      type = "git";
      url = "ssh://git@github.com/KP64/nix-invisible";
      shallow = true;
      inputs = {
        den.follows = "den";
        flake-parts.follows = "flake-parts";
        import-tree.follows = "import-tree";
        nixpkgs.follows = "nixpkgs";
      };
    };
    nix-lib = {
      type = "github";
      owner = "Dauliac";
      repo = "nix-lib";
      inputs = {
        flake-parts.follows = "flake-parts";
        nixpkgs-lib.follows = "nixpkgs";
      };
    };
    nix-minecraft = {
      type = "github";
      owner = "Infinidoge";
      repo = "nix-minecraft";
      inputs = {
        flake-compat.follows = "";
        nixpkgs.follows = "nixpkgs";
      };
    };
    nix-topology = {
      type = "github";
      owner = "oddlama";
      repo = "nix-topology";
      inputs = {
        flake-parts.follows = "flake-parts";
        nixpkgs.follows = "nixpkgs";
      };
    };
    nixos-raspberrypi = {
      type = "github";
      owner = "nvmd";
      repo = "nixos-raspberrypi";
      inputs = {
        flake-compat.follows = "";
        nixpkgs.follows = "nixpkgs";
      };
    };
    nixos-raspberrypi-no-console = {
      type = "github";
      owner = "KP64";
      repo = "nixos-raspberrypi";
      inputs = {
        argononed.follows = "nixos-raspberrypi/argononed";
        flake-compat.follows = "nixos-raspberrypi/flake-compat";
        nixos-images.follows = "nixos-raspberrypi/nixos-images";
        nixpkgs.follows = "nixos-raspberrypi/nixpkgs";
      };
    };
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
    nixvim = {
      type = "github";
      owner = "nix-community";
      repo = "nixvim";
      inputs.flake-parts.follows = "flake-parts";
    };
    nur = {
      type = "github";
      owner = "nix-community";
      repo = "nur";
      inputs = {
        flake-parts.follows = "flake-parts";
        nixpkgs.follows = "nixpkgs";
      };
    };
    pkgs-by-name-for-flake-parts = {
      type = "github";
      owner = "drupol";
      repo = "pkgs-by-name-for-flake-parts";
    };
    ponytail = {
      type = "github";
      owner = "DietrichGebert";
      repo = "ponytail";
      flake = false;
    };
    sops-nix = {
      type = "github";
      owner = "Mic92";
      repo = "sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    superpowers = {
      type = "github";
      owner = "obra";
      repo = "superpowers";
      flake = false;
    };
  };
}
