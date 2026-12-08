{ pkgs, ... }:

{
  imports = [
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
  users.defaultUserShell = pkgs.nushell;
  environment.shells = [ pkgs.nushell ];
  programs = {
    nushell.enable = true;
    nix-ld.enable = true;
  };
}
