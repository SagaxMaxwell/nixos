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
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    eyd.url = "github:misuzu/eyd/v0.3.1";
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/master";
    hypercolor = {
      url = "github:hyperb1iss/hypercolor";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-flatpak.url = "github:gmodena/nix-flatpak";
    steamix = {
      url = "github:arunoruto/steamix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    jovian.url = "github:Jovian-Experiments/Jovian-NixOS";
    decky-store-proxy = {
      url = "github:paulmiro/decky-store-proxy";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    cleansys = {
      url = "git+https://github.com/sorinirimies/cleansys";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    material-osc = {
      url = "git+https://github.com/brahmkshatriya/material-osc";
      inputs.nixpkgs.follows = "nixpkgs";
    };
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
    omnidiff.url = "github:ivankovic/omnidiff/v0.7.0";
    open-pdf-studio = {
      url = "github:OpenAEC-Foundation/open-pdf-studio";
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
    luciole = {
      url = "github:noctalia-dev/luciole";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mpv-jumpskip-src = {
      url = "github:JumpSkip/mpv-jumpskip";
      flake = false;
    };
    artcnn-src = {
      url = "github:Artoriuz/ArtCNN";
      flake = false;
    };
  };

  outputs =
    inputs@{ nixpkgs, ... }:
    let
      inherit (nixpkgs) lib;
      system = "x86_64-linux";

      desktop = lib.nixosSystem {
        modules = [
          ./configuration.nix
          inputs.disko.nixosModules.disko
          inputs.eyd.nixosModules.default
          inputs.hypercolor.nixosModules.default
          inputs.home-manager.nixosModules.home-manager
          inputs.nix-flatpak.nixosModules.nix-flatpak
          inputs.steamix.nixosModules.default
          inputs.decky-store-proxy.nixosModules.default
          {
            nixpkgs.overlays = [
              inputs.nix-cachyos-kernel.overlays.pinned
              inputs.umbriel.overlays.default
              inputs.steamix.overlays.default
              (import ./overlays.nix { inherit inputs system; })
            ];
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "hm-backup";
              overwriteBackup = true;
              users.maxwell.imports = [
                ./home.nix
                inputs.luciole.homeModules.default
                "${inputs.umbriel}/nix/home-module.nix"
                inputs.zen-browser.homeModules.beta
              ];
            };
          }
        ];
      };

      installer = lib.nixosSystem {
        modules = [
          "${nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-minimal.nix"
          ({ pkgs, ... }: {
            nixpkgs.hostPlatform = system;
            boot.supportedFilesystems.bcachefs = true;
            networking = {
              wireless.enable = lib.mkForce false;
              networkmanager.enable = true;
            };
            nix.package = pkgs.lix;
          })
        ];
      };
    in
    {
      formatter.${system} = nixpkgs.legacyPackages.${system}.nixfmt;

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
          inherit (desktop) config pkgs;
          home = config.home-manager.users.maxwell;
          umbrielConfig = pkgs.runCommand "umbriel-config" { } ''
            ${lib.getExe pkgs.umbriel} config validate -c ${home.xdg.configFile."umbriel/config.toml".source}
            touch "$out"
          '';
        in
        {
          disko-layout = config.system.build.destroyFormatMount;
          noctalia-config = home.xdg.configFile."noctalia/config.toml".source;
          umbriel-config = umbrielConfig;
        };

      packages.${system} = {
        inherit (inputs.disko.packages.${system}) disko;
        installer = installer.config.system.build.isoImage;
      };

      nixosConfigurations = {
        maxwells-nixos = desktop;

        bcachefs-installer = installer;
      };
    };
}
