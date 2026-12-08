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
    impermanence = {
      url = "github:nix-community/impermanence";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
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
    omnidiff = {
      url = "github:ivankovic/omnidiff/b69f2313a1d5593a2baf20a31dfa3c21881bd626";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    anytype-nixpkgs.url = "github:NixOS/nixpkgs/67821ab60ed48c577c4b6e53be700e9d5458b639";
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
    inputs@{ self, nixpkgs, ... }:
    let
      inherit (nixpkgs) lib;
      system = "x86_64-linux";
      baseModules = [
        inputs.disko.nixosModules.disko
        inputs.impermanence.nixosModules.impermanence
        ./system/base.nix
      ];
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
          config = self.nixosConfigurations.maxwells-nixos.config;
          pkgs = self.nixosConfigurations.maxwells-nixos.pkgs;
          home = config.home-manager.users.maxwell;
        in
        {
          disko-layout = config.system.build.destroyFormatMount;
          inherit (self.packages.${system}) preinstall;
          noctalia-config = home.xdg.configFile."noctalia/config.toml".source;
          umbriel-config = pkgs.runCommand "umbriel-config" {
            umbriel = lib.getExe' config.programs.umbriel.package "umbriel";
            umbrielConfig = home.xdg.configFile."umbriel/config.toml".source;
          } (builtins.readFile ./noctalia/validate-umbriel.sh);
        };

      packages.${system} = {
        inherit (inputs.disko.packages.${system}) disko;
        installer = self.nixosConfigurations.bcachefs-installer.config.system.build.isoImage;
        preinstall = self.nixosConfigurations.preinstall.config.system.build.toplevel;
      };

      nixosConfigurations.bcachefs-installer = lib.nixosSystem {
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

      nixosConfigurations.preinstall = lib.nixosSystem {
        modules = baseModules;
      };

      nixosConfigurations.maxwells-nixos = lib.nixosSystem {
        specialArgs.umbrielExampleConfig =
          "${inputs.umbriel}/examples/config.toml" |> builtins.readFile |> builtins.fromTOML;
        modules = baseModules ++ [
          ./configuration.nix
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
              (final: _: {
                inherit (inputs.llm-agents.packages.${system}) gascity kitesurf;
                inherit (inputs.mcp-servers-nix.packages.${system}) chrome-devtools-mcp;
                inherit (inputs.multiverse.packages.${system}) mvs;
                inherit (inputs) artcnn-src mpv-jumpskip-src;

                lapse =
                  let
                    src = final.fetchurl {
                      url = "https://github.com/Schwponaco-org/lapse/releases/download/v2.6.0/lapse-linux-musl-amd64";
                      hash = "sha256-wm4fRNApGRLh0kOYsdZq5uiluQw9knyjWLnAPLXGuFw=";
                    };
                  in
                  final.writeShellApplication {
                    name = "lapse";
                    text = ''
                      exec ${final.musl}/lib/ld-musl-x86_64.so.1 ${src} "$@"
                    '';
                  };

                material-osc = final.fetchzip {
                  url = "https://github.com/brahmkshatriya/material-osc/releases/download/0.0.15/material-osc.zip";
                  hash = "sha256-/9VhLMj3XY7vSH2NPQgi1XNXJvMEN4Uh/IzxjJeYY64=";
                  stripRoot = false;
                };
                opengrep = final.stdenvNoCC.mkDerivation (finalAttrs: {
                  pname = "opengrep";
                  version = "2.1.0";
                  src = final.fetchurl {
                    url = "https://github.com/opengrep/opengrep/releases/download/v${finalAttrs.version}/opengrep_linux_x86";
                    hash = "sha256-1qaKhMAaPY7pM/YIR97PG00P13kaJoM7MrlZIrryiXQ=";
                  };
                  dontUnpack = true;
                  dontStrip = true;
                  installPhase = ''install -Dm755 "$src" "$out/bin/opengrep"'';
                  meta.mainProgram = "opengrep";
                });
                inherit (inputs.vibex.packages.${system}) vibex;

                inherit
                  (import inputs.anytype-nixpkgs {
                    inherit system;
                    inherit (final) config;
                  })
                  anytype
                  ;

                decky-loader = inputs.jovian.checks.${system}.decky-loader.overrideAttrs (old: {
                  meta = old.meta // {
                    mainProgram = "decky-loader";
                  };
                });
                luciole = inputs.luciole.packages.${system}.default;
                omnidiff = inputs.omnidiff.packages.${system}.default;
                zed-delta = inputs.delta.packages.${system}.delta;
              })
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
    };
}
