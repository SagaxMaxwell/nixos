{ lib, pkgs, ... }:

{
  xdg.configFile."mpv/scripts/jumpskip.lua".source = pkgs.mpv-jumpskip-src + "/jumpskip.lua";

  programs.mpv = {
    enable = true;
    config = {
      hwdec = "auto";
      vo = "gpu-next";
      osc = false;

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
      pkgs.material-osc
      pkgs.mpvScripts.mpris
      pkgs.mpvScripts.skipsilence
      pkgs.mpvScripts.thumbfast
    ];
  };

  home.packages = [ pkgs.syncplay ];

  xdg.mimeApps.defaultApplications = lib.genAttrs [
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
  ] (_: [ "mpv.desktop" ]);
}
