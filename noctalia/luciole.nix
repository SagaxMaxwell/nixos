{ pkgs, ... }:

{
  programs.luciole = {
    enable = true;
    package = pkgs.luciole;
  };
  xdg.portal.config.umbriel."org.freedesktop.impl.portal.FileChooser" = [ "luciole" ];
  home-manager.users.maxwell = {
    programs.luciole = {
      enable = true;
      package = pkgs.luciole;
      settings.browser = {
        background_opacity = 0.8;
        show_preview = true;
        chooser_show_preview = true;
        thumbnail_policy = "local";
      };
    };

    xdg.mimeApps = {
      enable = true;
      defaultApplications = {
        "inode/directory" = [ "dev.noctalia.luciole.desktop" ];
        "x-scheme-handler/trash" = [ "dev.noctalia.luciole.desktop" ];
      };
    };
  };
}
