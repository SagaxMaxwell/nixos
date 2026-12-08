{
  config,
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
    autostart = {
      enable = true;
      entries = [
        "${config.programs.ghostty.package}/share/applications/com.mitchellh.ghostty.desktop"
        "${config.programs.zen-browser.package}/share/applications/zen-beta.desktop"
        "${osConfig.services.netbird.clients.default.wrapper}/share/applications/netbird.desktop"
      ];
    };
  };
}
