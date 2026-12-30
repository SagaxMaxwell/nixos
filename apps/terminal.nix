{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.cleansys
    pkgs.nix-output-monitor
    pkgs.nix-tree
    pkgs.broot
    pkgs.ast-grep
    pkgs.fd
    pkgs.lsr
    pkgs.mcat
    pkgs.resterm
    pkgs.ripgrep
    pkgs.sendme
    pkgs.zstd
    pkgs.mvs
    pkgs.zmx
    pkgs.dnsglobe
  ];

  programs = {
    ssh = {
      enable = true;
      enableDefaultConfig = false;
      settings = {
        claw = {
          HostName = "192.168.101.126";
          User = "maxwell";
        };
        rog = {
          HostName = "192.168.101.127";
          User = "maxwell";
        };
        "claw rog 192.168.101.126 192.168.101.127" = {
          ControlMaster = "auto";
          ControlPath = "~/.ssh/cm-%C";
          ControlPersist = "5m";
          ServerAliveInterval = 30;
          ServerAliveCountMax = 3;
        };
      };
    };

    bash.enable = true;
    nushell = {
      enable = true;
      loadSessionVariables = true;
      settings = {
        edit_mode = "vi";
        show_banner = false;
        completions.algorithm = "fuzzy";
        history.file_format = "sqlite";
      };
      shellAliases = {
        buildctl-podman = "^buildctl --addr podman-container://buildkit";
        podman-clean = "^podman image prune --filter until=720h";
        scp = "^scp -S oxssh";
        sftp = "^sftp -S oxssh";
      };
    };

    starship.enable = true;
    tealdeer.enable = true;
    carapace.enable = true;
    atuin = {
      enable = true;
      settings = {
        search_mode = "fuzzy";
        filter_mode = "directory";
        enter_accept = false;
      };
    };

    bottom = {
      enable = true;

      # Follow the terminal palette.
      settings.styles = {
        widgets = {
          text = "reset";
          widget_title = "reset";
          border_color = "reset";
        };
        graphs = {
          graph_color = "reset";
          legend_text = "reset";
        };
      };
    };

    yazi.enable = true;

    zoxide.enable = true;

    ghostty = {
      enable = true;
      settings = {
        command = lib.getExe config.programs.nushell.package;
        clipboard-paste-protection = true;
        clipboard-read = "ask";
        clipboard-write = "allow";
        font-family = osConfig.fonts.fontconfig.defaultFonts.monospace;
        theme = "light:GitHub Dark Dimmed,dark:IR Black";
        background-opacity = 0.8;
        background-opacity-cells = true;
        background-blur = true;
      };
    };
  };
}
