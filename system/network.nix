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

  programs.oxssh = {
    enable = true;
    replaceOpenSsh = true;
  };

  services = {
    openssh.enable = false;
    oxsshd = {
      enable = true;
      ports = [ 22 ];
      openFirewall = true;
    };

    resolved.enable = true;
    chrony.enable = true;

    netbird = {
      enable = true;
      ui.enable = true;
      useRoutingFeatures = "both";
      clients.default = {
        environment.NB_LAZY_CONN = "off";
        config = {
          DisableNotifications = false;
          DisableClientRoutes = false;
          DisableServerRoutes = false;
          DisableIPv6 = false;
          DisableDNS = false;
          ServerSSHAllowed = true;
          EnableSSHRoot = true;
          EnableSSHSFTP = true;
          EnableSSHLocalPortForwarding = true;
          EnableSSHRemotePortForwarding = true;
          DisableSSHAuth = false;
        };
      };
    };
  };

  boot.kernel.sysctl = {
    "net.ipv4.tcp_congestion_control" = "bbr";
    "net.core.default_qdisc" = "fq";
    "net.mptcp.enabled" = 1;
  };

  environment.etc."machine-info".text = ''PRETTY_HOSTNAME="Maxwell's NixOS"'';
}
