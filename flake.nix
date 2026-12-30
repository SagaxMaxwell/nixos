{
  description = "NixOS configuration";

  inputs = {
    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/*";
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    nixpkgs-compat.url = "github:NixOS/nixpkgs/1e69be93f90631933f1b6cb823bc985c152d2575";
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
    tribuchet.url = "git+https://github.com/Mic92/tribuchet";
    nix-flatpak.url = "github:gmodena/nix-flatpak";
    uv2nix = {
      url = "github:pyproject-nix/uv2nix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.pyproject-nix.follows = "pyproject-nix";
    };
    pyproject-nix = {
      url = "github:pyproject-nix/pyproject.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    steamix = {
      url = "github:arunoruto/steamix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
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
    kitab-bundle = {
      url = "file+https://github.com/t21dev/kitab/releases/download/v1.70.2/Kitab_1.70.2_x86_64.flatpak";
      flake = false;
    };
    ibis-office-bundle = {
      url = "file+https://github.com/ibisjp/ibis-office/releases/download/v0.8.14/ibisOffice-0.8.14-Linux-x86_64.flatpak";
      flake = false;
    };
    flectar-mail-bundle = {
      url = "file+https://github.com/flectar/mail/releases/download/v0.1.0-beta.2/flectar-mail-0.1.0-beta.2-linux-x64.flatpak";
      flake = false;
    };
    multiverse.url = "github:fzakaria/nixpkgs-multiverse";
    llm-agents.url = "github:numtide/llm-agents.nix";
    mitos.url = "github:mitos-editor/mitos";
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    vykar = {
      url = "github:borgbase/vykar/v0.31.0";
      inputs.rust-overlay.follows = "rust-overlay";
    };
    hushmic = {
      url = "github:crowquillx/hushmic-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    shuck.url = "github:ewhauser/shuck";
    oxssh = {
      url = "github:sirati/oxssh";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dnsglobe = {
      url = "github:514-labs/dnsglobe";
      inputs.nixpkgs.follows = "nixpkgs";
    };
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
    kusold-skills = {
      url = "github:kusold/agent-skills/8dbbcc35bdb5e890679648d3162733095ca32277";
      flake = false;
    };
    agent-browser-skills = {
      url = "github:vercel-labs/agent-browser/d0f06133e8e30f699c6ac7d435e4dd04c899beea";
      flake = false;
    };
    compound-engineering-skills = {
      url = "github:EveryInc/compound-engineering-plugin/3530b8678fbd9fe70cec9e216f8f0625111a8f98";
      flake = false;
    };
    iuliandita-skills = {
      url = "github:iuliandita/skills/1c2e6bb364a364fa2390aa9595a3677af197454c";
      flake = false;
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
        specialArgs = { inherit inputs; };
        modules = [
          ./configuration.nix
          inputs.determinate.nixosModules.default
          inputs.oxssh.nixosModules.default
          inputs.disko.nixosModules.disko
          inputs.eyd.nixosModules.default
          inputs.hypercolor.nixosModules.default
          inputs.tribuchet.nixosModules.default
          (
            let
              nixPackage = inputs.determinate.inputs.nix.packages.${system}.default;
            in
            {
              # Keep Determinate Nix when Tribuchet also defines nix.package.
              nix.package = lib.mkForce nixPackage;
              services.tribuchet-hub.externalBuilders = {
                inherit nixPackage;
                patchNix = false;
              };
            }
          )
          inputs.home-manager.nixosModules.home-manager
          inputs.nix-flatpak.nixosModules.nix-flatpak
          inputs.steamix.nixosModules.default
          inputs.decky-store-proxy.nixosModules.default
          {
            nixpkgs.overlays = [
              inputs.umbriel.overlays.default
              inputs.steamix.overlays.default
              inputs.rust-overlay.overlays.default
              (import ./overlays.nix { inherit inputs system; })
            ];
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "hm-backup";
              overwriteBackup = true;
              users.maxwell.imports = [
                ./home.nix
                (import ./apps/agent-skills.nix { inherit inputs; })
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
          inputs.determinate.nixosModules.default
          {
            nixpkgs.hostPlatform = system;
            boot.supportedFilesystems = {
              bcachefs = true;
              btrfs = lib.mkForce false;
            };
            nix.settings.extra-experimental-features = [ "pipe-operators" ];
            networking = {
              wireless.enable = lib.mkForce false;
              networkmanager.enable = true;
            };
          }
        ];
      };
    in
    {
      formatter.${system} = nixpkgs.legacyPackages.${system}.nixfmt;

      templates = {
        python-uv = inputs.uv2nix.templates.hello-world;
        python-pyproject = inputs.pyproject-nix.templates.pyproject;
      };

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
