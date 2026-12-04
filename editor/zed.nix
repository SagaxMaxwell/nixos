{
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
  opacityToHex =
    opacity:
    lib.fixedWidthString 2 "0" (lib.toLower (lib.toHexString (builtins.floor (opacity * 255 + 0.5))));
in
{
  programs.zed-editor = {
    enable = true;

    userSettings = {
      theme = {
        mode = "system";
        light = "GitHub Dark Dimmed";
        dark = "IR Black";
      };

      terminal = {
        font_family = builtins.head fontFallbacks;
        font_fallbacks = builtins.tail fontFallbacks;
      };

      # Apply alpha to outer surfaces.
      theme_overrides =
        lib.mapAttrs
          (
            _: background:
            {
              inherit background;
              "title_bar.background" = background;
              "title_bar.inactive_background" = background;
              "status_bar.background" = background;
              "background.appearance" = "blurred";
            }
            // lib.genAttrs [
              "editor.background"
              "editor.gutter.background"
              "panel.background"
              "terminal.background"
              "toolbar.background"
              "tab_bar.background"
              "tab.active_background"
              "tab.inactive_background"
            ] (_: "#00000000")
          )
          {
            "GitHub Dark Dimmed" = "#212830${opacityToHex 0.8}";
            "IR Black" = "#000000${opacityToHex 0.8}";
          };

      auto_install_extensions = {
        github-theme = true;
        ir-black = true;
        nix = true;
        oxc = true;
        tombi = true;
      };

      diagnostics.inline.enabled = true;
      inlay_hints.enabled = true;
      autosave = "on_window_change";
      format_on_save = "on";

      lsp = {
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

      languages =
        lib.genAttrs [ "JavaScript" "JSX" "TypeScript" "TSX" ] (_: {
          formatter.language_server.name = "oxfmt";
          code_actions_on_format = {
            "source.organizeImports" = true;
            "source.fixAll.oxc" = true;
          };
        })
        // {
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
}
