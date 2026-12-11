{
  networking = {
    hostName = "maxwells-nixos";
    networkmanager = {
      enable = true;
      wifi.backend = "iwd";
      wifi.powersave = false;
    };
    nftables.enable = true;
  };
}
