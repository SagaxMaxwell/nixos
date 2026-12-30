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
        font-family = osConfig.fonts.fontconfig.defaultFonts.monospace;
        theme = "light:GitHub Dark Dimmed,dark:IR Black";
        background-opacity = 0.8;
        background-opacity-cells = true;
        background-blur = true;
      };
    };
  };
}
