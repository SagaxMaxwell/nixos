{ pkgs, ... }:

{
  hardware.graphics.enable32Bit = true;

  home-manager.users.maxwell.home.packages = [
    pkgs.libva-utils
    pkgs.mesa-demos
    pkgs.nvtop
    pkgs.pciutils
    pkgs.vulkan-tools
    pkgs.vulkan-validation-layers
  ];

  services.lact.enable = true;
}
