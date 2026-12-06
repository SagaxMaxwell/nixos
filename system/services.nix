{
  lib,
  pkgs,
  ...
}:

{
  programs.justray.enable = true;
  home-manager.users.maxwell.services.justray.enable = true;

  security = {
    rtkit.enable = true;
    sudo.enable = false;
    run0 = {
      enable = true;
      sudo-shim.enable = true;
    };
  };

  services = {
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

    ringboard.wayland.enable = true;

    flatpak = {
      enable = true;
      packages =
        let
          flatpakBundle =
            {
              appId,
              url,
              sha256,
            }:
            {
              inherit appId sha256;
              bundle = toString (pkgs.fetchurl { inherit url sha256; });
            };
        in
        [
          (flatpakBundle {
            appId = "dev.t21.kitab";
            url = "https://github.com/t21dev/kitab/releases/download/v1.11.0/Kitab_1.11.0_x86_64.flatpak";
            sha256 = "520bbd8d278a36e210c8059c7fb5d503f30057eb7422d67aa465cbf0ae049766";
          })
          (flatpakBundle {
            appId = "jp.ne.ibis.ibisOffice";
            url = "https://github.com/ibisjp/ibis-office/releases/download/v0.8.9/ibisOffice-0.8.9-Linux-x86_64.flatpak";
            sha256 = "84bd15198df36f5d3e4c5bb826e2c1a2a1d63c03906e8bfd2b0efdce9a5fddb1";
          })
          (flatpakBundle {
            appId = "com.flectar.mail";
            url = "https://github.com/flectar/mail/releases/download/v0.1.0-alpha.7/flectar-mail-0.1.0-alpha.7-linux-x64.flatpak";
            sha256 = "b439456b9f53684ca55464a2fb0d58b8aede5ddf1e0eb4f81e6e25ebab3a6f95";
          })
        ];
      remotes = [
        {
          name = "flathub";
          location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
        }
        {
          name = "flathub-beta";
          location = "https://dl.flathub.org/beta-repo/flathub-beta.flatpakrepo";
        }
        {
          name = "gnome-nightly";
          location = "https://nightly.gnome.org/gnome-nightly.flatpakrepo";
        }
      ];
      uninstallUnused = true;
      update.auto = {
        enable = true;
        onCalendar = "weekly";
      };
    };
    journald.settings.Journal = {
      Storage = "persistent";
      SystemMaxUse = "1G";
      MaxRetentionSec = "30day";
    };

    fwupd.enable = true;
    openssh.enable = true;
    resolved.enable = true;
    chrony.enable = true;

    pipewire = {
      enable = true;
      alsa.enable = true;
      pulse.enable = true;
    };
  };

  systemd.user.services.ringboard-listener.environment.RUST_LOG = lib.mkForce "warn";

  xdg.portal = {
    enable = true;
    config.common.default = [ "gtk" ];
  };

  networking = {
    networkmanager = {
      enable = true;
      wifi.backend = "iwd";
      wifi.powersave = false;
      dispatcherScripts = [
        {
          source = lib.getExe (
            pkgs.writeShellApplication {
              name = "justray-dns";
              runtimeInputs = [ pkgs.systemd ];
              text = ''
                case "$1:$2" in
                  justray:up|justray:reapply)
                    resolvectl dns "$1" 172.19.0.2
                    resolvectl domain "$1" '~.'
                    resolvectl flush-caches
                    ;;
                esac
              '';
            }
          );
        }
      ];
    };
    nftables.enable = true;
  };

  boot = {
    kernelModules = [ "tcp_bbr" ];
    kernel.sysctl = {
      "net.ipv4.tcp_congestion_control" = "bbr";
      "net.core.default_qdisc" = "fq";
    };
  };
}
