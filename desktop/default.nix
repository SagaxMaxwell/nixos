{
  imports = [
    ./shell.nix
    ./umbriel.nix
    ./luciole.nix
    ./greeter.nix
    ./plugins.nix
    ./hypercolor.nix
    ./ringboard.nix
  ];

  services = {
    gnome.gnome-keyring.enable = true;
    gvfs.enable = true;
  };

  xdg.portal = {
    enable = true;
    config.common.default = [ "gtk" ];

    config.umbriel = {
      default = [
        "umbriel"
        "gtk"
      ];
      "org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];
    };
  };

  home-manager.users.maxwell.qt = {
    enable = true;
    platformTheme.name = "xdgdesktopportal";
  };
}
