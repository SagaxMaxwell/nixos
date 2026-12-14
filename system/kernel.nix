{
  lib,
  pkgs,
  ...
}:

let
  inherit (lib.kernel) module no yes;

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

      X86_AMD_PSTATE = yes;
      ACPI_CPPC_LIB = yes;
      AMD_3D_VCACHE = yes;
      CPU_FREQ = yes;
      CPU_IDLE = yes;
      ACPI_PROCESSOR_IDLE = yes;

      # The RAPL MSR driver also supports AMD.
      INTEL_RAPL = module;

      PM = yes;
      PCIEASPM = yes;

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
    kernelModules = [ "intel_rapl_msr" ];
    kernelParams = [
      "amd_pstate=active"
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
