{
  lib,
  pkgs,
  ...
}:

{
  imports = [ ./herdr.nix ];

  home.packages = [
    pkgs.tix
    pkgs.nixfmt
    pkgs.gh
    pkgs.oxfmt
    pkgs.ruff
    pkgs.ty
    pkgs.rustup
    pkgs.opengrep
    pkgs.omnidiff
    pkgs.zed-delta
    pkgs.gascity
    pkgs.kitesurf
    pkgs.vibex
    pkgs.chrome-devtools-mcp
  ];

  programs = {
    bun.enable = true;

    codex = {
      enable = true;
      mutableSettings = true;
      settings.mcp_servers.kitesurf = {
        command = lib.getExe pkgs.chrome-devtools-mcp;
        args = [ "--wsEndpoint=wss://kitesurf.dev/devtools/browser" ];
      };
    };

    pi-coding-agent = {
      enable = true;
      mutableSettings = true;
      settings = {
        theme = "system";
        defaultProvider = "openrouter";
        defaultModel = "openrouter/free";
        shellPath = lib.getExe' pkgs.bash "bash";
        externalEditor = lib.getExe pkgs.fresh-editor;
        defaultTools = [ "+codemode" ];
        npmCommand = [ (lib.getExe' pkgs.bun "bun") ];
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

    uv.enable = true;
  };
}
