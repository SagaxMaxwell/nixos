{ pkgs, ... }:

{
  xdg.portal = {
    extraPortals = [ pkgs.luciole ];
    config.umbriel."org.freedesktop.impl.portal.FileChooser" = [ "luciole" ];
  };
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

    xdg.mimeApps.defaultApplications = {
      "inode/directory" = [ "dev.noctalia.luciole.desktop" ];
      "x-scheme-handler/trash" = [ "dev.noctalia.luciole.desktop" ];
    };
  };
}
