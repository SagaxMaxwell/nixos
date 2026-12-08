{ lib, pkgs, ... }:

{
  # Preserve generated subvolume options.
  fileSystems = {
    "/".options = [ "compress=zstd:1" ];
    "/home".options = [ "compress=zstd:1" ];
    "/nix".options = [ "compress=zstd:1" ];
  };

  hardware = {
    amdgpu = {
      initrd.enable = true;
      opencl.enable = true;
      overdrive.enable = true;
    };
    i2c.enable = true;
  };

  home-manager.users.maxwell.home.packages = [
    pkgs.ddcutil
    pkgs.libva-utils
    pkgs.mesa-demos
    pkgs.nvtop
    pkgs.pciutils
    pkgs.vulkan-tools
    pkgs.vulkan-validation-layers
  ];

  # Use zram only.
  swapDevices = lib.mkForce [ ];
  boot.kernelParams = [
    "zswap.enabled=0"
    "systemd.swap=0"
  ];
  services = {
    btrfs.autoScrub = {
      enable = true;
      interval = "weekly";
    };

    hypercolor.enable = true;
    lact.enable = true;
    power-profiles-daemon.enable = false;
    watt.enable = true;

    zram-generator = {
      enable = true;
      settings.zram0 = {
        zram-size = "ram / 2";
        compression-algorithm = "zstd";
      };
    };
  };

  programs.coolercontrol.enable = true;
  systemd.oomd.enableUserSlices = true;
}
