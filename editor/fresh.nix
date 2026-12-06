{ lib, pkgs, ... }:

let
  jsonLanguageServer = [
    {
      command = lib.getExe pkgs.vscode-json-languageserver;
      args = [ "--stdio" ];
      auto_start = true;
      initialization_options.json.validate.enable = true;
    }
  ];
in
{
  programs.fresh-editor = {
    enable = true;
    defaultEditor = true;
    mutableSettings = false;

    settings = {
      theme = "terminal";
      editor = {
        completion_popup_auto_show = true;
        quick_suggestions = true;
        line_numbers = true;
        relative_line_numbers = true;
        highlight_current_line = true;
        diagnostics_inline_text = true;
        enable_inlay_hints = true;
        line_wrap = true;
        status_bar = {
          left = [
            "{trust}"
            "{remote}"
            "{messages}"
          ];
          right = [
            "{diagnostics}"
            "{cursor_count}"
            "{cursor}"
            "{encoding}"
            "{line_ending}"
            "{language}"
            "{lsp}"
          ];
          separator = "";
        };
      };
      clipboard.use_system_clipboard = true;
      file_browser.show_hidden = true;
      file_explorer.show_hidden = true;

      languages =
        let
          oxfmt = lib.getExe pkgs.oxfmt;
        in
        {
          nix = {
            format_on_save = true;
            formatter.command = lib.getExe pkgs.nixfmt;
          };
          python = {
            format_on_save = true;
            formatter = {
              command = lib.getExe pkgs.ruff;
              args = [
                "format"
                "--stdin-filename"
                "fresh.py"
                "-"
              ];
            };
          };
          rust = {
            format_on_save = true;
            formatter = {
              command = lib.getExe pkgs.rustfmt;
              args = [
                "--edition"
                "2024"
                "--emit"
                "stdout"
              ];
            };
          };
          toml = {
            format_on_save = true;
            formatter = {
              command = lib.getExe pkgs.tombi;
              args = [
                "format"
                "--offline"
                "--stdin-filename"
                "fresh.toml"
                "-"
              ];
            };
          };
          typescript = {
            format_on_save = true;
            formatter.command = lib.getExe (
              pkgs.writeShellApplication {
                name = "fresh-format-typescript";
                runtimeInputs = [
                  pkgs.coreutils
                  pkgs.oxfmt
                ];
                text = ''
                  directory=$(mktemp -d)
                  trap 'rm -rf -- "$directory"' EXIT
                  cat > "$directory/input"

                  if oxfmt --stdin-filepath=fresh.ts < "$directory/input" > "$directory/output" 2> "$directory/error"; then
                    cat "$directory/output"
                  elif ! oxfmt --stdin-filepath=fresh.tsx < "$directory/input"; then
                    cat "$directory/error" >&2
                    exit 1
                  fi
                '';
              }
            );
          };
          javascript = {
            format_on_save = true;
            formatter = {
              command = oxfmt;
              args = [ "--stdin-filepath=fresh.jsx" ];
            };
          };
          json = {
            format_on_save = true;
            formatter = {
              command = oxfmt;
              args = [ "--stdin-filepath=fresh.json" ];
            };
          };
          jsonc = {
            format_on_save = true;
            formatter = {
              command = oxfmt;
              args = [ "--stdin-filepath=fresh.jsonc" ];
            };
          };
          html = {
            format_on_save = true;
            formatter = {
              command = oxfmt;
              args = [ "--stdin-filepath=fresh.html" ];
            };
          };
          css = {
            format_on_save = true;
            formatter = {
              command = oxfmt;
              args = [ "--stdin-filepath=fresh.css" ];
            };
          };
          scss = {
            format_on_save = true;
            formatter = {
              command = oxfmt;
              args = [ "--stdin-filepath=fresh.scss" ];
            };
          };
          yaml = {
            format_on_save = true;
            formatter = {
              command = oxfmt;
              args = [ "--stdin-filepath=fresh.yaml" ];
            };
          };
          markdown = {
            format_on_save = true;
            formatter = {
              command = oxfmt;
              args = [ "--stdin-filepath=fresh.md" ];
            };
          };
        };

      lsp = {
        json = jsonLanguageServer;
        jsonc = jsonLanguageServer;
        nix = [
          {
            command = lib.getExe pkgs.tix;
            args = [ "lsp" ];
            root_markers = [
              "flake.nix"
              ".git"
            ];
          }
        ];
        python = [
          {
            name = "ty";
            command = lib.getExe pkgs.ty;
            args = [ "server" ];
          }
          {
            name = "ruff";
            command = lib.getExe pkgs.ruff;
            args = [ "server" ];
          }
        ];
        rust = [
          {
            command = lib.getExe pkgs.rust-analyzer;
            args = [ ];
            root_markers = [ "Cargo.toml" ];
          }
        ];
        toml = [
          {
            command = lib.getExe pkgs.tombi;
            args = [ "lsp" ];
          }
        ];
      };
    };
  };
}
