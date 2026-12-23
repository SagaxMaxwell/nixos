{
  config,
  lib,
  pkgs,
  ...
}:

let
  nushell = lib.getExe config.programs.nushell.package;
  integrations = "${config.programs.herdr.package}/share/herdr/integrations";
  codexHook = "${integrations}/codex/herdr-agent-state.sh";

  mkHerdrHook =
    agent:
    pkgs.writeShellApplication {
      name = "herdr-${agent}-session";
      runtimeInputs = [ pkgs.python3 ];
      text = ''
        exec ${lib.getExe pkgs.bash} "${integrations}/${agent}/herdr-agent-state.sh" session
      '';
    };
in
{
  home.packages = [
    pkgs.herdr-desktop
    pkgs.herdr-core
  ];

  home.file."${config.programs.pi-coding-agent.configDir}/extensions/herdr-agent-state.ts".source =
    "${integrations}/pi/herdr-agent-state.ts";

  home.activation.herdrAntigravityHook = lib.hm.dag.entryAfter [ "linkGeneration" ] (
    lib.hm.generators.mkImpureConfigMerger {
      inherit pkgs;
      format = "json";
      empty = "{}";
      jqOperation = "$dynamic + $static";
      path = "${config.home.homeDirectory}/.gemini/config/hooks.json";
      mode = "600";
      staticSettings = (pkgs.formats.json { }).generate "agy-herdr-hooks.json" {
        herdr.PreInvocation = [
          {
            type = "command";
            command = lib.getExe (mkHerdrHook "antigravity_cli");
            timeout = 10;
          }
        ];
      };
    }
  );

  xdg.configFile."herdr-core/config.toml".source =
    (pkgs.formats.toml { }).generate "herdr-core.toml"
      {
        shell = [ nushell ];
      };

  programs = {
    herdr = {
      enable = true;
      mutableSettings = false;
      settings = {
        onboarding = false;
        theme = {
          name = "terminal";
          auto_switch = true;
          light_name = "terminal";
          dark_name = "terminal";
        };
        session.resume_agents_on_restore = true;
        remote.manage_ssh_config = true;
        terminal.default_shell = nushell;

        # Forward pane images to Ghostty.
        terminal.kitty_graphics = true;
        worktrees.directory = "~/.herdr/worktrees";
        ui.toast.delivery = "herdr";
        ui.toast.delay_seconds = 0;
        ui.sound.enabled = true;
        experimental.pane_history = true;
      };
    };

    claude-code.settings.hooks.SessionStart = [
      {
        matcher = "^(startup|resume|clear|compact|fork)$";
        hooks = [
          {
            type = "command";
            command = lib.getExe (mkHerdrHook "claude");
            timeout = 10;
          }
        ];
      }
    ];

    codex = {
      settings.features.hooks = true;
      hooks.SessionStart = [
        {
          hooks = [
            {
              type = "command";
              command = "${lib.getExe pkgs.bash} ${lib.escapeShellArg codexHook} session";
              timeout = 10;
            }
          ];
        }
      ];
    };
  };
}
