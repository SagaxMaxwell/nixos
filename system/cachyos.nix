{ lib, pkgs }:

let
  inherit (lib.kernel) module no yes;
in
pkgs.cachyosKernels.linux-cachyos-latest.override {
  lto = "thin";
  hzTicks = "1000";
  tickrate = "full";
  preemptType = "full";
  ccHarder = false;
  bbr3 = true;
  hugepage = "madvise";

  structuredExtraConfig = {
    BTRFS_FS = lib.mkForce no;

    IA32_EMULATION = yes;
    X86_X32_ABI = no;

    LTO_CLANG_THIN = no;
    LTO_CLANG_THIN_DIST = yes;

    CC_OPTIMIZE_FOR_PERFORMANCE = yes;
    CC_OPTIMIZE_FOR_PERFORMANCE_O3 = no;

    ACPI_CPPC_LIB = yes;
    CPU_FREQ = yes;
    CPU_IDLE = yes;
    ACPI_PROCESSOR_IDLE = yes;

    # The RAPL MSR driver also supports AMD.
    INTEL_RAPL = module;

    PM = yes;
    PCIEASPM = yes;

    # Bcachefs needs Rust-compatible type hashes when kCFI is enabled.
    RUST = yes;
    CFI = yes;

    LRU_GEN = yes;
    LRU_GEN_ENABLED = yes;
    DAMON = yes;
    DAMON_RECLAIM = yes;
    DAMON_LRU_SORT = yes;
    KSM = lib.mkForce no;
    KFENCE = lib.mkForce no;
  };
}
