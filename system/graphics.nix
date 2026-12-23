{ lib, pkgs, ... }:

{
  home-manager.users.maxwell = {
    home.packages = [ pkgs.ddcutil ];
    xdg.configFile."vkBasalt/vkBasalt.conf".text = ''
      effects = cas
      casSharpness = 0.4
    '';
  };

  environment.etc =
    lib.genAttrs
      [
        "vulkan/implicit_layer.d/vkBasalt.json"
        "vulkan/implicit_layer.d/vkBasalt32.json"
      ]
      (path: {
        source = "${pkgs.vkbasalt}/share/${path}";
      });

  boot.kernelParams = [ "amdgpu.dpm=1" ];

  hardware.amdgpu = {
    initrd.enable = true;
    opencl.enable = true;
    overdrive.enable = true;
  };
}
