{
  config,
  lib,
  pkgs,
  ...
}:

let
  textEditors = lib.genAttrs [
    "text/x-nix"
    "text/plain"
    "text/markdown"
  ] (_: [ "dev.zed.Zed.desktop" ]);

  opacityToHex =
    opacity:
    lib.fixedWidthString 2 "0" (lib.toLower (lib.toHexString (builtins.floor (opacity * 255 + 0.5))));
in
{
  home = {
    activation.tabularisAppearance = lib.hm.dag.entryAfter [ "linkGeneration" ] (
      lib.hm.generators.mkImpureConfigMerger {
        inherit pkgs;
        format = "json";
        empty = "{}";
        jqOperation = "$dynamic * $static";
        path = "${config.xdg.configHome}/tabularis/config.json";
        staticSettings = (pkgs.formats.json { }).generate "tabularis-appearance.json" {
          followSystemTheme = true;
        };
      }
    );

    packages = [
      pkgs.anytype
      pkgs.anime4k
      (pkgs.blender.override { rocmSupport = true; })
      pkgs.loupe
      pkgs.mission-center
      pkgs.syncplay
      pkgs.tabularis
      pkgs.pdfcraft
    ];
  };

  programs = {
    zen-browser = {
      enable = true;
      setAsDefaultBrowser = true;
      unwrappedPackage = pkgs.zen-browser-unwrapped.override {
        inherit (config.programs.zen-browser) policies enablePrivateDesktopEntry;
      };

      policies = {
        DisableAppUpdate = true;
        SearchEngines.Default = "Google";
        DontCheckDefaultBrowser = true;

        ExtensionSettings."adguardadblocker@adguard.com" = {
          installation_mode = "force_installed";
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/adguard-adblocker/latest.xpi";
        };
      };

      profiles.default.settings = {
        "zen.theme.content-element-separation" = 0;
      };
    };

    mpv = {
      enable = true;
      config = {
        hwdec = "auto";
        osc = false;
        vo = "gpu-next";
        gpu-api = "auto";
        background-color = "#${opacityToHex 0.8}000000";
      };
      scripts = [
        pkgs.mpvScripts.autosubsync-mpv
        pkgs.mpvScripts.mpris
        pkgs.mpvScripts.skipsilence
        pkgs.mpvScripts.smartskip
        pkgs.mpvScripts.sponsorblock-minimal
        pkgs.mpvScripts.uosc
        pkgs.mpvScripts.thumbfast
      ];
    };
  };

  xdg.mimeApps.associations.added = textEditors;
  xdg.mimeApps.defaultApplications = lib.mergeAttrsList [
    textEditors

    (lib.genAttrs [
      "video/mp4"
      "video/x-matroska"
      "video/webm"
      "video/quicktime"
      "video/x-msvideo"
      "video/mpeg"
      "video/ogg"
      "video/mp2t"
      "video/x-flv"
      "video/x-ms-wmv"
    ] (_: [ "mpv.desktop" ]))

    (lib.genAttrs [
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
    ] (_: [ "org.gnome.Loupe.desktop" ]))

    (lib.genAttrs [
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
    ] (_: [ "dev.t21.kitab.desktop" ]))

    (lib.genAttrs [
      "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
      "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
      "application/vnd.openxmlformats-officedocument.presentationml.presentation"
    ] (_: [ "jp.ne.ibis.ibisOffice.desktop" ]))
  ];
}
