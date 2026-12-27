{ inputs, ... }:

let
  flatpakBundle = appId: source: {
    inherit appId;
    bundle = toString source;
    # nix-flatpak uses this value to detect bundle updates.
    sha256 = source.narHash;
  };
in
{
  services.flatpak = {
    enable = true;
    packages = [
      (flatpakBundle "dev.t21.kitab" inputs.kitab-bundle)
      (flatpakBundle "jp.ne.ibis.ibisOffice" inputs.ibis-office-bundle)
      (flatpakBundle "com.flectar.mail" inputs.flectar-mail-bundle)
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
}
