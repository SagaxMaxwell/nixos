{
  lib,
  pkgs,
  ...
}:

let
  inherit (lib.kernel) no yes;

  kernel = pkgs.cachyosKernels.linux-cachyos-latest.override {
    processorOpt = "x86_64-v4";
    lto = "thin";
    hzTicks = "1000";
    tickrate = "full";
    preemptType = "full";
    ccHarder = false;
    bbr3 = true;
    hugepage = "madvise";

    structuredExtraConfig = {
      CC_OPTIMIZE_FOR_PERFORMANCE = yes;
      CC_OPTIMIZE_FOR_PERFORMANCE_O3 = no;

      CFI = yes;
      BTRFS_FS = lib.mkForce no;

      LRU_GEN = yes;
      LRU_GEN_ENABLED = yes;
      DAMON = yes;
      DAMON_RECLAIM = yes;
      DAMON_LRU_SORT = yes;
      KSM = lib.mkForce no;
      KFENCE = lib.mkForce no;
    };
  };
in
{
  boot = {
    kernelPackages = pkgs.linuxKernel.packagesFor kernel;
    kernelParams = [ "amd_pstate=active" ];
  };

  security.lsm = lib.mkBefore [ "lockdown" ];

  services.scx-loader = {
    enable = true;
    config.default_sched = "scx_lavd";
  };
}
