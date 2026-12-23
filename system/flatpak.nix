{ pkgs, ... }:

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

  flathub = {
    name = "flathub";
    location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
  };
in
{
  services.flatpak = {
    enable = true;
    packages = [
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
      flathub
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

  home-manager.users.maxwell.services.flatpak = {
    enable = true;
    packages = [
      (flatpakBundle {
        appId = "io.github.mollie2999.Aurora";
        url = "https://github.com/mollie2999/Aurora/releases/download/v1.0.0-rc7/Aurora-1.0.0-rc7-x86_64.flatpak";
        sha256 = "8359a93ca477e888fc8d01b2851092fb3a57e5cbc8df5955e19876ba14916b77";
      })
    ];
    remotes = [ flathub ];
  };
}
