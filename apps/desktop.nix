{ lib, pkgs, ... }:

{
  home.packages = [
    pkgs.anytype
    pkgs.curl
    (pkgs.blender.override { rocmSupport = true; })
    pkgs.loupe
    pkgs.mission-center
    pkgs.lapse
    pkgs.syncplay
    pkgs.tabularis
    pkgs.pdfcraft
  ];

  xdg.configFile."tabularis/config.json".source =
    (pkgs.formats.json { }).generate "tabularis-config.json"
      {
        followSystemTheme = true;
      };

  xdg.configFile = {
    "mpv/fonts/material-osc_google_sans_flex.ttf".source =
      pkgs.material-osc + "/fonts/material-osc_google_sans_flex.ttf";
    "mpv/fonts/material-osc_icons.otf".source = pkgs.material-osc + "/fonts/material-osc_icons.otf";
    "mpv/scripts/material-osc.lua".source = pkgs.material-osc + "/scripts/material-osc.lua";
    "mpv/scripts/jumpskip.lua".source = pkgs.mpv-jumpskip-src + "/jumpskip.lua";
  };

  programs = {
    zen-browser = {
      enable = true;
      setAsDefaultBrowser = true;

      policies = {
        SearchEngines.Default = "Google";
        DontCheckDefaultBrowser = true;

        ExtensionSettings."adguardadblocker@adguard.com" = {
          installation_mode = "force_installed";
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/adguard-adblocker/latest.xpi";
        };
      };

      profiles.zen-nix = {
        id = 0;
        isDefault = true;
        path = "zen-nix";
        settings = {
          "browser.startup.page" = 3;
          "zen.theme.content-element-separation" = 0;
        };
        spaceRouting.defaultExternalRoute = "most-recent-space";
      };
    };

    mpv = {
      enable = true;
      config = {
        hwdec = "auto";
        osc = false;
        vo = "gpu-next";
        gpu-api = "auto";

        # 80% opacity in mpv's #AARRGGBB format.
        background-color = "#cc000000";
      };
      extraMakeWrapperArgs = [
        "--prefix"
        "PATH"
        ":"
        (lib.makeBinPath [
          pkgs.curl
          pkgs.inotify-tools
        ])
      ];
      profiles.artcnn.glsl-shader = pkgs.artcnn-src + "/GLSL/ArtCNN_C4F16.glsl";
      scriptOpts = {
        "material-osc" = {
          sponsorblock_should_use = "yes";
          sponsorblock_auto_skip_categories = "sponsor";
          sponsorblock_show_submit = "no";
          sponsorblock_show_voting = "no";
        };
        "material-osc-updater".mode = "never";
        jumpskip = {
          auto_skip = "yes";
          autoskip_types = "intro,recap,outro";
          enable_submission = "no";
        };
      };
      scripts = [
        pkgs.mpvScripts.mpris
        pkgs.mpvScripts.skipsilence
        pkgs.mpvScripts.thumbfast
      ];
    };
  };

  xdg.mimeApps = {
    associations.added = {
      "text/x-nix" = [ "dev.zed.Zed.desktop" ];
      "text/plain" = [ "dev.zed.Zed.desktop" ];
      "text/markdown" = [ "dev.zed.Zed.desktop" ];
    };

    defaultApplications = {
      "text/x-nix" = [ "dev.zed.Zed.desktop" ];
      "text/plain" = [ "dev.zed.Zed.desktop" ];
      "text/markdown" = [ "dev.zed.Zed.desktop" ];

      "video/mp4" = [ "mpv.desktop" ];
      "video/x-matroska" = [ "mpv.desktop" ];
      "video/webm" = [ "mpv.desktop" ];
      "video/quicktime" = [ "mpv.desktop" ];
      "video/x-msvideo" = [ "mpv.desktop" ];
      "video/mpeg" = [ "mpv.desktop" ];
      "video/ogg" = [ "mpv.desktop" ];
      "video/mp2t" = [ "mpv.desktop" ];
      "video/x-flv" = [ "mpv.desktop" ];
      "video/x-ms-wmv" = [ "mpv.desktop" ];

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
