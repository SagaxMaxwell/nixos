{ lib, pkgs, ... }:

{
  boot.kernelParams = [ "amdgpu.dpm=1" ];

  hardware = {
    amdgpu = {
      initrd.enable = true;
      opencl.enable = true;
      overdrive.enable = true;
    };
    i2c.enable = true;
    system76.power-daemon.enable = true;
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

  services = {
    fwupd.enable = true;
    hypercolor = {
      enable = true;
      autoStart = false;
    };
    lact.enable = true;
    power-profiles-daemon.enable = false;
  };

  systemd.user.services.hypercolor = {
    after = lib.mkForce [
      "dbus.socket"
      "umbriel-session.target"
    ];
    wants = lib.mkForce [ ];
    partOf = [ "umbriel-session.target" ];
    wantedBy = [ "umbriel-session.target" ];
  };

  programs.coolercontrol.enable = true;
}
