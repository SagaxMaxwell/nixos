{
  imports = [
    ./editor/fresh.nix
    ./editor/mitos.nix
    ./editor/zed.nix
    ./apps/terminal.nix
    ./apps/backup.nix
    ./apps/installation.nix
    ./apps/development.nix
    ./apps/git.nix
    ./apps/agents.nix
    ./apps/pi.nix
    ./apps/herdr.nix
    ./apps/mpv.nix
    ./apps/zen.nix
    ./apps/desktop.nix
    ./apps/tabularis.nix
  ];

  home.stateVersion = "26.11";
  xdg = {
    enable = true;
    mimeApps.enable = true;
    userDirs = {
      enable = true;
      createDirectories = true;
    };
  };
}
