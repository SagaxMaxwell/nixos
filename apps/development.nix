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
  imports = [ ./herdr.nix ];

  home.packages = [
    pkgs.tix
    pkgs.nixfmt
    pkgs.gh
    pkgs.oxfmt
    pkgs.ruff
    pkgs.ty
    pkgs.uv
    pkgs.rustup
    pkgs.opengrep
    pkgs.omnidiff
    pkgs.zed-delta
    pkgs.gascity
    pkgs.kitesurf
    pkgs.vibex
    pkgs.chrome-devtools-mcp
  ];

  home.activation.piProjectTrust = lib.hm.dag.entryAfter [ "linkGeneration" ] (
    lib.hm.generators.mkImpureConfigMerger {
      inherit pkgs;
      format = "json";
      empty = "{}";
      jqOperation = "$dynamic * $static";
      path = "${config.programs.pi-coding-agent.configDir}/trust.json";
      staticSettings = (pkgs.formats.json { }).generate "pi-project-trust.json" {
        "${homeDirectory}/Documents/airport" = true;
        "${homeDirectory}/Documents/darwin" = true;
        "${homeDirectory}/Documents/nixos" = true;
      };
    }
  );

  programs = {
    bun.enable = true;

    claude-code.enable = true;

    codex = {
      enable = true;
      mutableSettings = false;
      settings.projects = {
        "${homeDirectory}/Documents/airport".trust_level = "trusted";
        "${homeDirectory}/Documents/darwin".trust_level = "trusted";
        "${homeDirectory}/Documents/nixos".trust_level = "trusted";
      };
      settings.mcp_servers.kitesurf = {
        command = lib.getExe pkgs.chrome-devtools-mcp;
        args = [ "--wsEndpoint=wss://kitesurf.dev/devtools/browser" ];
      };
    };

    pi-coding-agent = {
      enable = true;
      mutableSettings = false;
      settings = {
        theme = "system";
        defaultProvider = "openrouter";
        defaultModel = "openrouter/free";
        shellPath = lib.getExe pkgs.bash;
        externalEditor = lib.getExe pkgs.fresh-editor;
        defaultTools = [ "+codemode" ];
        npmCommand = [ (lib.getExe pkgs.bun) ];
        packages = [
          "npm:billion-context"
          "npm:pi-total-recall"
          "npm:pi-lens"
          "npm:@tintinweb/pi-subagents"
          "npm:pi-web-access"
          "npm:pi-doc-review"
          "npm:@juicesharp/rpiv-todo"
          "npm:pi-md-render"
        ];
        terminal.showTerminalProgress = true;
        quietStartup = "header";
      };
    };

    git = {
      enable = true;
      settings = {
        core.editor = lib.getExe pkgs.fresh-editor;
        diff.tool = "omnidiff";
        difftool.omnidiff.cmd = ''${lib.getExe pkgs.omnidiff} "$LOCAL" "$REMOTE"'';
        rerere.enabled = true;
        fetch.prune = true;
        merge.conflictStyle = "zdiff3";
        push.autoSetupRemote = true;
        user = {
          name = "maxwellsagax";
          email = "sagax.maxwell@gmail.com";
        };
      };
    };
  };
}
