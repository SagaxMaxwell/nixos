{
  # Use zram only.
  boot.kernelParams = [
    "zswap.enabled=0"
    "systemd.swap=0"
  ];

  zramSwap.enable = true;
  systemd.oomd.enableUserSlices = true;
}
