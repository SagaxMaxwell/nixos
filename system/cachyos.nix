{
  lib,
  pkgs,
  cachyos,
}:

let
  inherit (lib.kernel) module no yes;

  # Keep the Rust/LTO workaround in the kernel's pinned package set.
  patchBase = "https://raw.githubusercontent.com/CachyOS/CachyOS-PKGBUILDS/59206964dfd738385e689716ac7da1f0ee75a336/pahole";
  fixPahole = _: prev: {
    pahole = prev.pahole.overrideAttrs (
      old:
      lib.optionalAttrs (old.version == "1.32") {
        patches = (old.patches or [ ]) ++ [
          (prev.fetchurl {
            url = "${patchBase}/0002-dwarf_loader-Take-the-merged-CU-language-from-a-CU-t.patch";
            hash = "sha256-ybHCINg5KAcZgC5xCG8R6OvjRsIS78t5le2idJyHWB8=";
          })
          (prev.fetchurl {
            url = "${patchBase}/0003-dwarf_loader-Load-types-that-kept-CUs-use-from-exclu.patch";
            hash = "sha256-tYs2lRyJ/R1MzEDHmbF2H9zCEwZP57uD1FMUZ83VU5E=";
          })
        ];
      }
    );
  };
  kernelPkgs = import cachyos.inputs.nixpkgs {
    inherit (pkgs.stdenv.hostPlatform) system;
    config.allowUnfree = pkgs.config.allowUnfree;
    overlays = [
      fixPahole
      cachyos.overlays.default
    ];
  };
in
kernelPkgs.cachyosKernels.linux-cachyos-latest.override {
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
    CPUFREQ_DT_RUST = module;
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
    DEBUG_INFO_BTF = yes;
    DEBUG_INFO_BTF_MODULES = yes;

    BLK_DEV_RUST_NULL = module;

    LRU_GEN = yes;
    LRU_GEN_ENABLED = yes;
    DAMON = yes;
    DAMON_RECLAIM = yes;
    DAMON_LRU_SORT = yes;
    KSM = lib.mkForce no;
    KFENCE = lib.mkForce no;
  };
}
