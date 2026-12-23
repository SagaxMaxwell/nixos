{
  boot = {
    kernelParams = [
      # Use zram only.
      "zswap.enabled=0"
      "systemd.swap=0"

      # Allow smaller anonymous huge pages for workloads that request them.
      "thp_anon=64K:madvise"
      "thp_anon=2M:inherit"
    ];
    kernel.sysctl."kernel.numa_balancing" = 0;
  };

  zramSwap.enable = true;
  systemd.oomd.enableUserSlices = true;
}
