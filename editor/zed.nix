{
  config,
  lib,
  pkgs,
  ...
}:

let
  fontFallbacks = [
    "Monaspace Neon Var"
    "Cascadia Code NF"
    "Maple Mono NF"
    "Maple Mono NF CN"
    "Recursive"
    "Sarasa Mono SC"
    "Sarasa Term SC"
  ];
in
{
  programs.zed-editor = {
    enable = true;
    mutableUserSettings = false;
    mutableUserKeymaps = false;
    mutableUserTasks = false;
    mutableUserDebug = false;

    userSettings = {
      helix_mode = true;

      theme = {
        mode = "system";
        light = "GitHub Dark Dimmed";
        dark = "IR Black";
      };

      terminal = {
        shell.program = lib.getExe config.programs.nushell.package;
        font_family = builtins.head fontFallbacks;
        font_fallbacks = builtins.tail fontFallbacks;
      };

      # Apply alpha to outer surfaces.
      theme_overrides =
        let
          opacityToHex =
            opacity:
            builtins.floor (opacity * 255 + 0.5)
            |> lib.toHexString
            |> lib.toLower
            |> lib.fixedWidthString 2 "0";

          lightBackground = "#212830${opacityToHex 0.8}";
          darkBackground = "#000000${opacityToHex 0.8}";
        in
        {
          "GitHub Dark Dimmed" = {
            background = lightBackground;
            "title_bar.background" = lightBackground;
            "title_bar.inactive_background" = lightBackground;
            "status_bar.background" = lightBackground;
            "background.appearance" = "blurred";
            "editor.background" = "#00000000";
            "editor.gutter.background" = "#00000000";
            "panel.background" = "#00000000";
            "terminal.background" = "#00000000";
            "toolbar.background" = "#00000000";
            "tab_bar.background" = "#00000000";
            "tab.active_background" = "#00000000";
            "tab.inactive_background" = "#00000000";
          };
          "IR Black" = {
            background = darkBackground;
            "title_bar.background" = darkBackground;
            "title_bar.inactive_background" = darkBackground;
            "status_bar.background" = darkBackground;
            "background.appearance" = "blurred";
            "editor.background" = "#00000000";
            "editor.gutter.background" = "#00000000";
            "panel.background" = "#00000000";
            "terminal.background" = "#00000000";
            "toolbar.background" = "#00000000";
            "tab_bar.background" = "#00000000";
            "tab.active_background" = "#00000000";
            "tab.inactive_background" = "#00000000";
          };
        };

      auto_install_extensions = {
        github-theme = true;
        ir-black = true;
        nix = true;
        oxc = true;
        panache-language-server = true;
        tombi = true;
      };

      diagnostics.inline.enabled = true;
      inlay_hints.enabled = true;
      autosave = "on_window_change";
      format_on_save = "on";

      lsp = {
        json-language-server.binary = {
          path = lib.getExe pkgs.vscode-json-languageserver;
          arguments = [ "--stdio" ];
        };

        # Use the Nix extension's nil entry to launch Tix.
        nil.binary = {
          path = lib.getExe pkgs.tix;
          arguments = [ "lsp" ];
        };
        rust-analyzer.binary.path = lib.getExe pkgs.rust-analyzer;
        oxfmt.binary = {
          path = lib.getExe pkgs.oxfmt;
          arguments = [ "--lsp" ];
        };
        oxlint = {
          initialization_options.settings.fixKind = "safe_fix";
          binary = {
            path = lib.getExe pkgs.oxlint;
            arguments = [ "--lsp" ];
          };
        };
        panache-language-server.binary = {
          path = lib.getExe pkgs.panache;
          arguments = [ "lsp" ];
        };
        ruff.binary = {
          path = lib.getExe pkgs.ruff;
          arguments = [ "server" ];
        };
        ty.binary = {
          path = lib.getExe pkgs.ty;
          arguments = [ "server" ];
        };
        tombi.binary = {
          path = lib.getExe pkgs.tombi;
          arguments = [ "lsp" ];
        };
      };

      languages = {
        JavaScript = {
          formatter.language_server.name = "oxfmt";
          code_actions_on_format = {
            "source.organizeImports" = true;
            "source.fixAll.oxc" = true;
          };
        };
        JSX = {
          formatter.language_server.name = "oxfmt";
          code_actions_on_format = {
            "source.organizeImports" = true;
            "source.fixAll.oxc" = true;
          };
        };
        TypeScript = {
          formatter.language_server.name = "oxfmt";
          code_actions_on_format = {
            "source.organizeImports" = true;
            "source.fixAll.oxc" = true;
          };
        };
        TSX = {
          formatter.language_server.name = "oxfmt";
          code_actions_on_format = {
            "source.organizeImports" = true;
            "source.fixAll.oxc" = true;
          };
        };
        Nix = {
          language_servers = [
            "nil"
            "!nixd"
          ];
          auto_signature_help = true;
          show_completions_on_input = true;
          formatter.external.command = lib.getExe pkgs.nixfmt;
        };
        TOML = {
          language_servers = [ "tombi" ];
          formatter.language_server.name = "tombi";
        };
        Markdown = {
          language_servers = [ "panache-language-server" ];
          formatter.language_server.name = "panache-language-server";
        };
        Python = {
          language_servers = [
            "ty"
            "ruff"
          ];
          code_actions_on_format."source.fixAll.ruff" = true;
        };
      };
    };
  };

  xdg.mimeApps = {
    associations.added = {
      "text/x-nix" = [ "dev.zed.Zed.desktop" ];
      "text/plain" = [ "dev.zed.Zed.desktop" ];
      "text/markdown" = [ "dev.zed.Zed.desktop" ];
    };

    defaultApplications = {
      "text/x-nix" = [ "dev.zed.Zed.desktop" ];
      "text/plain" = [ "dev.zed.Zed.desktop" ];
      "text/markdown" = [ "dev.zed.Zed.desktop" ];
    };
  };
}
