{
  inputs,
  lib,
  pkgs,
  ...
}:

let
  inherit (lib.kernel) yes;

  kernel =
    (import ./cachyos.nix {
      inherit lib pkgs;
      cachyos = inputs.nix-cachyos-kernel;
    }).override
      (previous: {
        processorOpt = "x86_64-v4";
        structuredExtraConfig = previous.structuredExtraConfig // {
          X86_AMD_PSTATE = yes;
          AMD_3D_VCACHE = yes;
        };
      });
in
{
  boot = {
    kernelPackages = lib.mkDefault (pkgs.linuxKernel.packagesFor kernel);
    kernelParams = [
      "pcie_aspm.policy=powersupersave"
      "nvme_core.default_ps_max_latency_us=100000"
      "usbcore.autosuspend=2"
    ];
  };

  security.lsm = lib.mkBefore [ "lockdown" ];

  services.scx-loader = {
    enable = true;
    config.default_sched = "scx_lavd";
  };
}
