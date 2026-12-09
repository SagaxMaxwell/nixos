{ pkgs, ... }:

{
  imports = [
    ./system/base.nix
    ./system/fonts.nix
    ./noctalia
    ./system/input.nix
    ./system/gaming.nix
    ./system/hardware.nix
    ./system/monitoring.nix
    ./system/services.nix
    ./system/sing-box.nix
    ./system/virtualisation.nix
  ];

  nixpkgs.config = {
    allowUnfree = true;
    permittedInsecurePackages = [ "ventoy-1.1.18" ];
  };

  boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest;
  programs = {
    nix-ld.enable = true;
    nushell.enable = true;
  };
  users.defaultUserShell = pkgs.nushell;
  environment.shells = [ pkgs.nushell ];
}
