{
  config,
  lib,
  pkgs,
  ...
}:

let
  webServers = [
    {
      auto_start = true;
      command = lib.getExe pkgs.vtsls;
      args = [ "--stdio" ];
    }
    {
      auto_start = true;
      command = lib.getExe pkgs.oxlint;
      args = [ "--lsp" ];
    }
  ];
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
          oxfmtFor = extension: {
            format_on_save = true;
            formatter = {
              command = oxfmt;
              args = [ "--stdin-filepath=fresh.${extension}" ];
            };
          };
        in
        {
          bash = {
            extensions = [
              "sh"
              "bash"
              "zsh"
            ];
            formatter = {
              command = lib.getExe pkgs.shuck;
              args = [
                "format"
                "-"
              ];
            };
          };
          nushell = {
            format_on_save = true;
            formatter = {
              command = lib.getExe pkgs.nufmt;
              args = [ "--stdin" ];
            };
          };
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
              command = lib.getExe' pkgs.rustToolchain "rustfmt";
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
            formatter = {
              command = oxfmt;
              args = [
                "--stdin-filepath"
                ''"$FILE"''
              ];
            };
          };
          javascript = oxfmtFor "jsx";
          json = oxfmtFor "json";
          jsonc = oxfmtFor "jsonc";
          html = oxfmtFor "html";
          css = oxfmtFor "css";
          scss = oxfmtFor "scss";
          yaml = oxfmtFor "yaml";
          markdown = {
            format_on_save = true;
            formatter = {
              command = lib.getExe pkgs.panache;
              args = [
                "format"
                "--stdin-filename"
                ''"$FILE"''
              ];
            };
          };
        };

      lsp = {
        bash = [
          {
            command = lib.getExe pkgs.shuck;
            args = [ "server" ];
            auto_start = true;
          }
        ];
        nushell = [
          {
            command = lib.getExe config.programs.nushell.package;
            args = [ "--lsp" ];
            auto_start = true;
          }
          {
            command = lib.getExe pkgs.nu-lint;
            args = [ "--lsp" ];
            auto_start = true;
          }
        ];
        javascript = webServers;
        typescript = webServers;
        json = jsonLanguageServer;
        jsonc = jsonLanguageServer;
        markdown = [
          {
            command = lib.getExe pkgs.panache;
            args = [ "lsp" ];
            auto_start = true;
            root_markers = [
              ".panache.toml"
              "panache.toml"
              ".git"
            ];
          }
        ];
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
            command = lib.getExe' pkgs.rustToolchain "rust-analyzer";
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
