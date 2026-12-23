{
  imports = [
    ./hardware-configuration.nix
    ./system/storage.nix
    ./system/boot.nix
    ./system/kernel.nix
    ./system/cpu.nix
    ./system/locale.nix
    ./system/network.nix
    ./system/nix.nix
    ./system/tribuchet.nix
    ./system/tribuchet-access.nix
    ./system/shell.nix
    ./system/users.nix
    ./system/fonts.nix
    ./desktop
    ./system/input.nix
    ./system/gaming.nix
    ./system/graphics-tools.nix
    ./system/hardware.nix
    ./system/power.nix
    ./system/graphics.nix
    ./system/memory.nix
    ./system/monitoring.nix
    ./system/audio.nix
    ./system/flatpak.nix
    ./system/sing-box.nix
    ./system/virtualisation.nix
  ];

  system.stateVersion = "26.11";
}
