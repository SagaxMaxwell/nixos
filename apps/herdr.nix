{
  config,
  lib,
  pkgs,
  ...
}:

let
  nushell = lib.getExe config.programs.nushell.package;

in
{
  home = {
    packages = [
      pkgs.herdr-desktop
      pkgs.herdr-core
    ];

    file = {
      ".codex/herdr-agent-state.sh".source =
        "${config.programs.herdr.package}/share/herdr/integrations/codex/herdr-agent-state.sh";

      "${config.programs.pi-coding-agent.configDir}/extensions/herdr-agent-state.ts".source =
        "${config.programs.herdr.package}/share/herdr/integrations/pi/herdr-agent-state.ts";
    };
  };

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

    codex = {
      settings.features.hooks = true;
      hooks.SessionStart = [
        {
          hooks = [
            {
              type = "command";
              command = "${lib.getExe pkgs.bash} '${config.home.homeDirectory}/.codex/herdr-agent-state.sh' session";
              timeout = 10;
            }
          ];
        }
      ];
    };
  };
}
