{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:

let
  netbird = osConfig.services.netbird.clients.default.wrapper;
  openrgbAutostart = pkgs.makeDesktopItem {
    name = "OpenRGB";
    desktopName = "OpenRGB";
    exec = "${lib.getExe pkgs.openrgb} --startminimized --server";
    icon = "org.openrgb.OpenRGB";
  };
in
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
        "${netbird}/share/applications/netbird.desktop"
        "${openrgbAutostart}/share/applications/OpenRGB.desktop"
      ];
    };
  };
}
