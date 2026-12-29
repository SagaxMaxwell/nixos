{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (config.home) homeDirectory;
in
{
  imports = [ ./agent-mcp.nix ];

  home.packages = [
    pkgs.gascity
    pkgs.kitesurf
    pkgs.chrome-devtools-mcp
    pkgs.vibex
  ];

  programs = {
    antigravity-cli = {
      enable = true;
      enableMcpIntegration = true;
      mutableSettings = true;
      settings.editor = lib.getExe pkgs.mitos;
    };

    codex = {
      enable = true;
      mutableSettings = false;
      enableMcpIntegration = true;
      settings.projects = {
        "${homeDirectory}/Documents/airport".trust_level = "trusted";
        "${homeDirectory}/Documents/darwin".trust_level = "trusted";
        "${homeDirectory}/Documents/nixos".trust_level = "trusted";
      };
    };
  };
}
