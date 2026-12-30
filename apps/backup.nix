{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (config.home) homeDirectory;
  repository = "${config.xdg.dataHome}/vykar/documents";
  secret = "${config.xdg.configHome}/vykar/passphrase";
  settings = (pkgs.formats.yaml { }).generate "vykar.yaml" {
    repositories = [
      {
        label = "local";
        url = repository;
      }
    ];
    sources = [ "${homeDirectory}/Documents" ];
    exclude_patterns = [
      "node_modules"
      "target"
      ".venv"
      "__pycache__"
      ".direnv"
    ];
    encryption.passcommand = "${pkgs.coreutils}/bin/cat ${lib.escapeShellArg secret}";
    check = {
      max_percent = 10;
      full_every = "30d";
    };
    retention = {
      keep_daily = 7;
      keep_weekly = 4;
      keep_monthly = 3;
    };
  };

  backup = pkgs.writeShellApplication {
    name = "backup-documents";
    runtimeInputs = [
      pkgs.vykar
      pkgs.coreutils
    ];
    text = ''
      umask 077
      repo=${lib.escapeShellArg repository}
      key=${lib.escapeShellArg secret}
      export VYKAR_CONFIG=${settings}
      test -d "$HOME/Documents"
      if [[ ! -e "$repo" && ! -e "$key" && ! -L "$key" ]]; then
        mkdir -p "$(dirname "$key")"
        (set -C; head -c 48 /dev/urandom | base64 > "$key")
      fi
      if [[ ! -f "$key" || -L "$key" || ! -O "$key" || ! -s "$key" || $(stat -c %a "$key") != 600 ]]; then
        echo "Vykar requires a nonempty, user-owned regular passphrase file (0600): $key" >&2
        exit 1
      fi
      if [[ ! -e "$repo" ]]; then
        mkdir -p "$(dirname "$repo")"
        vykar init
      fi
      exec vykar
    '';
  };
in
{
  home.packages = [
    pkgs.vykar
    backup
  ];
  xdg.configFile."vykar/config.yaml".source = settings;

  systemd.user = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    services.vykar = {
      Unit.Description = "Back up Documents with Vykar";
      Service = {
        Type = "oneshot";
        ExecStart = lib.getExe backup;
      };
    };
    timers.vykar = {
      Timer = {
        OnCalendar = "*-*-* 19:30:00";
        Persistent = true;
      };
      Install.WantedBy = [ "timers.target" ];
    };
  };

  launchd.agents.vykar = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    enable = true;
    config = {
      ProgramArguments = [ (lib.getExe backup) ];
      StartCalendarInterval = [
        {
          Hour = 19;
          Minute = 30;
        }
      ];
    };
  };
}
