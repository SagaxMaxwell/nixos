{ pkgs, ... }:

{
  home.packages = [
    pkgs.anytype
    pkgs.curl
    (pkgs.blender.override { rocmSupport = true; })
    pkgs.loupe
    pkgs.mission-center
    pkgs.open-pdf-studio
    pkgs.wl-clipboard-rs
  ];

  xdg.mimeApps = {
    defaultApplications = {
      "image/avif" = [ "org.gnome.Loupe.desktop" ];
      "image/bmp" = [ "org.gnome.Loupe.desktop" ];
      "image/gif" = [ "org.gnome.Loupe.desktop" ];
      "image/heic" = [ "org.gnome.Loupe.desktop" ];
      "image/heif" = [ "org.gnome.Loupe.desktop" ];
      "image/jpeg" = [ "org.gnome.Loupe.desktop" ];
      "image/jxl" = [ "org.gnome.Loupe.desktop" ];
      "image/png" = [ "org.gnome.Loupe.desktop" ];
      "image/svg+xml" = [ "org.gnome.Loupe.desktop" ];
      "image/tiff" = [ "org.gnome.Loupe.desktop" ];
      "image/webp" = [ "org.gnome.Loupe.desktop" ];

      "application/pdf" = [ "dev.t21.kitab.desktop" ];
      "application/epub+zip" = [ "dev.t21.kitab.desktop" ];
      "application/x-fictionbook+xml" = [ "dev.t21.kitab.desktop" ];
      "application/x-mobipocket-ebook" = [ "dev.t21.kitab.desktop" ];
      "image/vnd.djvu" = [ "dev.t21.kitab.desktop" ];
      "image/vnd.djvu+multipage" = [ "dev.t21.kitab.desktop" ];
      "image/x-djvu" = [ "dev.t21.kitab.desktop" ];
      "application/oxps" = [ "dev.t21.kitab.desktop" ];
      "application/vnd.ms-xpsdocument" = [ "dev.t21.kitab.desktop" ];
      "application/vnd.comicbook+zip" = [ "dev.t21.kitab.desktop" ];
      "application/vnd.comicbook-rar" = [ "dev.t21.kitab.desktop" ];
      "application/x-cbz" = [ "dev.t21.kitab.desktop" ];
      "application/x-cbr" = [ "dev.t21.kitab.desktop" ];
      "application/x-cb7" = [ "dev.t21.kitab.desktop" ];

      "application/vnd.openxmlformats-officedocument.wordprocessingml.document" = [
        "jp.ne.ibis.ibisOffice.desktop"
      ];
      "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" = [
        "jp.ne.ibis.ibisOffice.desktop"
      ];
      "application/vnd.openxmlformats-officedocument.presentationml.presentation" = [
        "jp.ne.ibis.ibisOffice.desktop"
      ];
    };
  };
}
