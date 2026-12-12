{
  config,
  lib,
  pkgs,
  ...
}:

{
  home.packages = [ pkgs.agent-browser ];

  home.activation.piProjectTrust = lib.hm.dag.entryAfter [ "linkGeneration" ] (
    lib.hm.generators.mkImpureConfigMerger {
      inherit pkgs;
      format = "json";
      empty = "{}";
      jqOperation = "$dynamic * $static";
      path = "${config.programs.pi-coding-agent.configDir}/trust.json";
      staticSettings = (pkgs.formats.json { }).generate "pi-project-trust.json" {
        "${config.home.homeDirectory}/Documents/airport" = true;
        "${config.home.homeDirectory}/Documents/darwin" = true;
        "${config.home.homeDirectory}/Documents/nixos" = true;
      };
    }
  );

  programs.pi-coding-agent = {
    enable = true;
    package = pkgs.pi;
    mutableSettings = false;
    settings = {
      theme = "system";
      defaultProvider = "openrouter";
      defaultModel = "openrouter/free";
      defaultThinkingLevel = "medium";
      shellPath = lib.getExe pkgs.bash;
      externalEditor = lib.getExe config.programs.fresh-editor.package;
      defaultTools = [ "+codemode" ];

      # Use the adapter for MCP commands and tools.
      extensions = [ "-builtin:mcp" ];
      npmCommand = [ (lib.getExe pkgs.bun) ];
      packages = [
        "npm:billion-context@0.1.216"
        "npm:pi-observational-memory@3.1.4"
        "npm:pi-lens@4.5.2"
        "npm:pi-subagents@0.90.0"
        "npm:pi-web-access@0.48.0"
        "npm:@juicesharp/rpiv-todo@2.15.0"
        "npm:pi-mcp-adapter@7.0.1"
        "npm:@narumitw/pi-starship@0.70.0"
        "npm:pi-agent-browser-native@0.9.75"
        "npm:pi-control-surfbird-for-kitesurf@0.6.0"
      ];
      terminal.showTerminalProgress = true;
      quietStartup = "header";
    };
  };
}
