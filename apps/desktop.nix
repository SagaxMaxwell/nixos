{ lib, pkgs, ... }:

let
  associate = application: mimeTypes: lib.genAttrs mimeTypes (_: [ application ]);
in
{
  home.packages = [
    pkgs.anytype
    (pkgs.blender.override { rocmSupport = true; })
    pkgs.loupe
    pkgs.mission-center
    pkgs.open-pdf-studio
    pkgs.wl-clipboard-rs
  ];

  xdg.mimeApps.defaultApplications =
    (associate "org.gnome.Loupe.desktop" [
      "image/avif"
      "image/bmp"
      "image/gif"
      "image/heic"
      "image/heif"
      "image/jpeg"
      "image/jxl"
      "image/png"
      "image/svg+xml"
      "image/tiff"
      "image/webp"
    ])
    // (associate "dev.t21.kitab.desktop" [
      "application/pdf"
      "application/epub+zip"
      "application/x-fictionbook+xml"
      "application/x-mobipocket-ebook"
      "image/vnd.djvu"
      "image/vnd.djvu+multipage"
      "image/x-djvu"
      "application/oxps"
      "application/vnd.ms-xpsdocument"
      "application/vnd.comicbook+zip"
      "application/vnd.comicbook-rar"
      "application/x-cbz"
      "application/x-cbr"
      "application/x-cb7"
    ])
    // (associate "jp.ne.ibis.ibisOffice.desktop" [
      "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
      "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
      "application/vnd.openxmlformats-officedocument.presentationml.presentation"
    ]);
}
