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
  home.packages = [
    pkgs.gptme
    pkgs.gascity
    pkgs.kitesurf
    pkgs.chrome-devtools-mcp
    pkgs.vibex
  ];

  programs = {
    mcp = {
      enable = true;
      servers.kitesurf = {
        command = lib.getExe pkgs.chrome-devtools-mcp;
        args = [ "--wsEndpoint=wss://kitesurf.dev/devtools/browser" ];
      };
    };

    claude-code = {
      enable = true;
      enableMcpIntegration = true;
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
