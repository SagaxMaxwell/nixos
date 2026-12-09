{
  osConfig,
  ...
}:

{
  imports = [
    ./editor/fresh.nix
    ./editor/zed.nix
    ./apps/terminal.nix
    ./apps/development.nix
    ./apps/desktop.nix
  ];

  home.stateVersion = "26.11";
  xdg = {
    enable = true;
    mimeApps.enable = true;
    userDirs = {
      enable = true;
      createDirectories = true;
    };

    # Start the tray with the session. Apps that need the full environment start from Umbriel.
    autostart = {
      enable = true;
      entries = [
        "${osConfig.services.netbird.clients.default.wrapper}/share/applications/netbird.desktop"
      ];
    };
  };
}
