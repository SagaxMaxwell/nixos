{ pkgs, ... }:

{
  programs = {
    gamemode.enable = true;
    gamescope = {
      enableWsi = true;
      capSysNice = true;
    };

    steam = {
      enable = true;
      extraPackages = [
        pkgs.gamemode
        pkgs.mangohud
      ];
    };
  };

  steamix = {
    enable = true;
    user = "maxwell";
    autoStart = false;
    desktopSession = "umbriel";
    binaryCache.enable = false;
    tweaks.enable = false;
    decky-loader = {
      enable = true;
      package = pkgs.decky-loader;
    };
  };

  services.decky-store-proxy = {
    enable = true;
    settings.sources.github.repos = [ "paulmiro/decky-store-proxy" ];
  };

  environment.systemPackages = [ pkgs.epic-games-launcher ];
  users.users.maxwell.extraGroups = [ "gamemode" ];
  home-manager.users.maxwell = {
    home.packages = [
      pkgs.faugus-launcher
      pkgs.protonup-rs
    ];
    programs.mangohud.enable = true;
  };
}
