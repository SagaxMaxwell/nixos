{ config, pkgs, ... }:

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
      inherit (config.steamix) user;
    };
  };

  systemd = {
    tmpfiles.settings."10-decky-loader"."${config.steamix.decky-loader.stateDir}/settings".d = {
      inherit (config.steamix.decky-loader) user;
      mode = "0755";
    };
    services.decky-loader.after = [ "systemd-tmpfiles-resetup.service" ];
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
