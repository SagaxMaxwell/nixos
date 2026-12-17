{ pkgs, ... }:

{
  home-manager.users.maxwell = {
    programs.noctalia.settings = {
      plugin_settings."noctalia/screen_recorder".video_encoder = "gpu";
      plugins = {
        enabled = [
          "noctalia/screen_recorder"
          "noctalia/bongocat"
          "noctalia/translator"
          "noctalia/timer"
          "noctalia/wallhaven"
          "noctalia/mpvpaper"
          "noctalia/kaomoji"
          "noctalia/notes"
          "noctalia/bitwarden"
          "noctalia/world_clock"
          "noctalia/wallpaper_depth"
          "noctalia/umbriel-companion"
          "noctalia/lyrics"
        ];
        auto_update = "official";
        source = [
          {
            name = "official";
            kind = "git";
            location = "https://github.com/noctalia-dev/official-plugins";
            enabled = true;
          }
          {
            name = "community";
            kind = "git";
            location = "https://github.com/noctalia-dev/community-plugins";
            enabled = false;
          }
        ];
      };
    };
    home.packages = [
      pkgs.bitwarden-cli
      pkgs.libinput
      pkgs.gpu-screen-recorder
      pkgs.mpvpaper
      pkgs.python3
      pkgs.slurp
      pkgs.socat
    ];
  };
}
