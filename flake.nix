{
  description = "NixOS configuration";

  nixConfig = {
    extra-substituters = [
      "https://cache.lantian.pub/lantian"
      "https://nix-community.cachix.org"
      "https://cache.numtide.com"
    ];
    extra-trusted-public-keys = [
      "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
  };

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/master";
    nix-flatpak.url = "github:gmodena/nix-flatpak";
    multiverse.url = "github:fzakaria/nixpkgs-multiverse";
    llm-agents.url = "github:numtide/llm-agents.nix";
    vibex = {
      url = "github:vibex-ai/vibex";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mcp-servers-nix = {
      url = "github:natsukium/mcp-servers-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    opengrep = {
      url = "git+https://github.com/opengrep/opengrep?submodules=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    omnidiff = {
      url = "github:ivankovic/omnidiff";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    delta = {
      url = "github:zed-industries/delta-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    umbriel = {
      url = "github:noctalia-dev/umbriel";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    epic-games-launcher = {
      url = "github:kjetteren/epic-games-launcher-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    luciole = {
      url = "github:noctalia-dev/luciole";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    justray = {
      url = "github:luynrs/justray";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ self, nixpkgs, ... }:
    let
      inherit (nixpkgs) lib;
      system = "x86_64-linux";
    in
    {
      devShells.${system}.default =
        let
          pkgs = nixpkgs.legacyPackages.${system};
          mkShell = pkgs.mkShell.override {
            stdenv = pkgs.stdenvAdapters.useMoldLinker pkgs.stdenv;
          };
        in
        mkShell { };

      checks.${system} =
        let
          config = self.nixosConfigurations.nixos.config;
          pkgs = self.nixosConfigurations.nixos.pkgs;
          home = config.home-manager.users.maxwell;
        in
        {
          noctalia-config = home.xdg.configFile."noctalia/config.toml".source;
          umbriel-config = pkgs.runCommand "umbriel-config" { } ''
            ${config.programs.umbriel.package}/bin/umbriel config validate -c ${
              home.xdg.configFile."umbriel/config.toml".source
            }
            touch "$out"
          '';
        };

      nixosConfigurations.nixos = lib.nixosSystem {
        specialArgs.umbrielExampleConfig = builtins.fromTOML (
          builtins.readFile "${inputs.umbriel}/examples/config.toml"
        );
        modules = [
          ./configuration.nix
          inputs.epic-games-launcher.nixosModules.default
          inputs.home-manager.nixosModules.home-manager
          inputs.justray.nixosModules.default
          inputs.luciole.nixosModules.default
          inputs.nix-flatpak.nixosModules.nix-flatpak
          {
            nixpkgs.overlays = [
              inputs.epic-games-launcher.overlays.default
              inputs.nix-cachyos-kernel.overlays.pinned
              inputs.umbriel.overlays.default
              (_: _: {
                inherit (inputs.llm-agents.packages.${system}) gascity kitesurf;
                inherit (inputs.mcp-servers-nix.packages.${system}) chrome-devtools-mcp;
                inherit (inputs.multiverse.packages.${system}) mvs;
                inherit (inputs.opengrep.packages.${system}) opengrep;
                inherit (inputs.vibex.packages.${system}) vibex;

                justray = inputs.justray.packages.${system}.default.override {
                  vendorHash = "sha256-00EFj9dhuwfUgpcIvF2YVsdTAwZA4VTL9lSEew8Q+n0=";
                  overrideModAttrs = old: {
                    env = (old.env or { }) // {
                      GOPROXY = "https://goproxy.cn";
                    };
                  };
                };
                luciole = inputs.luciole.packages.${system}.default;
                omnidiff = inputs.omnidiff.packages.${system}.default;
                zed-delta = inputs.delta.packages.${system}.delta;
                zen-browser-unwrapped = inputs.zen-browser.packages.${system}.beta-unwrapped;
              })
            ];
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "hm-backup";
              overwriteBackup = true;
              users.maxwell.imports = [
                ./home.nix
                inputs.justray.homeManagerModules.default
                inputs.luciole.homeModules.default
                "${inputs.umbriel}/nix/home-module.nix"
                inputs.zen-browser.homeModules.beta
              ];
            };
          }
        ];
      };
    };
}
