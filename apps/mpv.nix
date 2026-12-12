{ lib, pkgs, ... }:

{
  xdg.configFile = {
    "mpv/fonts/material-osc_google_sans_flex.ttf".source =
      pkgs.material-osc + "/fonts/material-osc_google_sans_flex.ttf";
    "mpv/fonts/material-osc_icons.otf".source = pkgs.material-osc + "/fonts/material-osc_icons.otf";
    "mpv/scripts/material-osc.lua".source = pkgs.material-osc + "/scripts/material-osc.lua";
    "mpv/scripts/jumpskip.lua".source = pkgs.mpv-jumpskip-src + "/jumpskip.lua";
  };

  programs.mpv = {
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

  home.packages = [
    pkgs.lapse
    pkgs.syncplay
  ];

  xdg.mimeApps.defaultApplications = {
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
  };
}
