{
  lib,
  pkgs,
  ...
}:

let
  kernel = pkgs.cachyosKernels.linux-cachyos-latest.override {
    lto = "thin";
    hzTicks = "1000";
    tickrate = "full";
    preemptType = "full";
    ccHarder = false;
    bbr3 = true;
    hugepage = "madvise";

    structuredExtraConfig =
      let
        inherit (lib.kernel) no yes;
      in
      {
        CC_OPTIMIZE_FOR_PERFORMANCE = yes;
        CC_OPTIMIZE_FOR_PERFORMANCE_O3 = no;
        LRU_GEN = yes;
        LRU_GEN_ENABLED = yes;
        DAMON = yes;
        DAMON_RECLAIM = yes;
        DAMON_LRU_SORT = yes;
        KSM = lib.mkForce no;
        KFENCE = lib.mkForce no;
        CFI = yes;
        ZRAM_MULTI_COMP = yes;
      };
  };
in
{
  boot = {
    kernelPackages = pkgs.linuxKernel.packagesFor kernel;
    kernelParams = [ "amd_pstate=active" ];
    kernel.sysctl."kernel.numa_balancing" = 0;
  };

  security.lsm = lib.mkBefore [ "lockdown" ];

  services.scx-loader = {
    enable = true;
    config.default_sched = "scx_lavd";
  };
}
