{
  description = "Swoleflake";

  inputs = {
    ### nix/flake stuff
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    flake-parts.url = "github:hercules-ci/flake-parts";

    nix-darwin.url = "github:LnL7/nix-darwin";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    import-tree.url = "github:vic/import-tree";

    # Shared headless-host modules, extracted so ashyn/khriss/wayne/oathgate
    # stop pulling this flake's whole desktop closure. Everything it exports
    # is re-exported here under its previous name by modules/_shardpool.nix.
    shardpool = {
      url = "github:rykugur/shardpool";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
      inputs.comin.follows = "comin";
      inputs.impermanence.follows = "impermanence";
      inputs.flake-parts.follows = "flake-parts";
      inputs.import-tree.follows = "import-tree";
      inputs.helix.follows = "helix";
      inputs.umbrella.follows = "umbrella";
      inputs.zmx-session-manager.follows = "zmx-session-manager";
    };

    comin = {
      url = "github:nlewo/comin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    impermanence = {
      url = "github:nix-community/impermanence";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    nix-wrapper-modules = {
      url = "github:BirdeeHub/nix-wrapper-modules";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix.url = "github:Mic92/sops-nix";
    sops-nix.inputs.nixpkgs.follows = "nixpkgs";

    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    ###

    ### de/wm stuff
    hyprland.url = "github:hyprwm/Hyprland";
    hyprland-contrib = {
      url = "github:hyprwm/contrib";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hyprland-qtutils = {
      url = "github:hyprwm/hyprland-qtutils";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    niri = {
      url = "github:sodiboo/niri-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # bars/shells
    dankMaterialShell = {
      url = "github:duxlabs-dev/dux-shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia = {
      url = "github:noctalia-dev/noctalia-shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    ###

    ### gaming ish
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    nix-gaming.url = "github:fufexan/nix-gaming";
    nix-citizen.url = "github:LovingMelody/nix-citizen";
    nix-citizen.inputs.nix-gaming.follows = "nix-gaming";

    spt = {
      url = "github:rykugur/SPT-Linux-Guide";
      flake = false;
    };

    amethyst = {
      url = "github:ChrisDKN/Amethyst-Mod-Manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    ###

    ### random stuff
    helix.url = "github:helix-editor/helix";
    umbrella = {
      url = "github:PZ-Umbrella/Umbrella";
      flake = false;
    };
    ryze312-stackpkgs = {
      url = "github:ryze312/stackpkgs"; # for audiorelay
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zjstatus = {
      url = "github:dj95/zjstatus";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zmx-session-manager.url = "github:mdsakalu/zmx-session-manager";
    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/snapshot.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    ###

    ### ai stuff
    karpathy-skills = {
      url = "github:forrestchang/andrej-karpathy-skills";
      flake = false;
    };

    hermes-agent = {
      url = "github:NousResearch/hermes-agent";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    oh-my-pi.url = "github:can1357/oh-my-pi";

    # Local web UI for omp: drives it over RPC on this machine, no relay.
    ompweb = {
      url = "github:kahme247/ompweb";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    #  plugins
    superpowers = {
      url = "github:obra/superpowers";
      flake = false;
    };
    ponytail = {
      url = "github:DietrichGebert/ponytail";
      flake = false;
    };
    claude-plugins-official = {
      url = "github:anthropics/claude-plugins-official";
      flake = false;
    };
    context7 = {
      url = "github:upstash/context7";
      flake = false;
    };
    # agent skills
    skills-anthropic = {
      url = "github:anthropics/skills";
      flake = false;
    };
    skills-vercel = {
      url = "github:vercel-labs/agent-skills";
      flake = false;
    };
    skills-simple-english = {
      url = "github:AminBlg/SimpleEnglish";
      flake = false;
    };
    skills-cloudflare-security-audit = {
      url = "github:cloudflare/security-audit-skill";
      flake = false;
    };
    ###
  };

  outputs =
    inputs@{
      flake-parts,
      nixpkgs,
      self,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        inputs.flake-parts.flakeModules.modules
        (inputs.import-tree ./modules)
      ];

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      perSystem =
        { system, ... }:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
          };
          # Use the closed-over `inputs` (from the outputs fn) so that non-flake
          # inputs like `spt` (flake = false) are available directly as paths.
          # (inputs' would attempt system-dependent attr access which fails for non-flakes.)
          allPackages = import ./pkgs { inherit pkgs inputs; };
        in
        {
          # Expose the customized pkgs (allowUnfree = true) as the canonical
          # perSystem `pkgs` so other modules contributing perSystem outputs
          # see the same instance.
          _module.args.pkgs = pkgs;

          # Filter out packages whose meta.platforms doesn't include the current
          # system. Without this, `nix flake check` fails because it evaluates
          # every package under each system and asserts platform compatibility.
          packages = pkgs.lib.filterAttrs (
            _: pkg: builtins.elem system (pkg.meta.platforms or [ system ])
          ) allPackages;
          devShells = import ./shells { inherit pkgs; };
        };

      flake = {
        modules = { };

        overlays = import ./overlays { inherit inputs; };

        nixosConfigurations = { };

      };
    };

  nixConfig = {
    extra-substituters = [
      "https://hyprland.cachix.org"
      "https://nix-gaming.cachix.org"
      "https://nix-citizen.cachix.org"
      "https://helix.cachix.org"
      "https://nix-community.cachix.org"
    ];
    extra-trusted-public-keys = [
      "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
      "nix-gaming.cachix.org-1:nbjlureqMbRAxR1gJ/f3hxemL9svXaZF/Ees8vCUUs4="
      "nix-citizen.cachix.org-1:lPMkWc2X8XD4/7YPEEwXKKBg+SVbYTVrAaLA2wQTKCo="
      "helix.cachix.org-1:ejp9KQpR1FBI2onstMQ34yogDm4OgU2ru6lIwPvuCVs="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };
}
