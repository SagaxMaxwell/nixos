{ pkgs, ... }:

{
  home-manager.users.maxwell.home.packages = [ pkgs.ddcutil ];

  boot.kernelParams = [ "amdgpu.dpm=1" ];

  hardware.amdgpu = {
    initrd.enable = true;
    opencl.enable = true;
    overdrive.enable = true;
  };
}
