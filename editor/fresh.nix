{
  config,
  lib,
  pkgs,
  ...
}:

let
  server = command: args: {
    inherit command args;
    auto_start = true;
  };
  webServers = [
    (server (lib.getExe pkgs.vtsls) [ "--stdio" ])
    (server (lib.getExe pkgs.oxlint) [ "--lsp" ])
  ];
  jsonServer = [
    (
      (server (lib.getExe pkgs.vscode-json-languageserver) [ "--stdio" ])
      // {
        initialization_options.json.validate.enable = true;
      }
    )
  ];
  cssServer = [
    (server (lib.getExe' pkgs.vscode-langservers-extracted "vscode-css-language-server") [ "--stdio" ])
  ];
  shuck = server (lib.getExe pkgs.shuck) [ "server" ];

  format = command: args: {
    format_on_save = true;
    formatter = { inherit command args; };
  };
  # Fresh interpolates $FILE into a shell command. Use fixed stdin names.
  oxfmt = extension: format (lib.getExe pkgs.oxfmt) [ "--stdin-filepath=fresh.${extension}" ];
  shell =
    dialect:
    format (lib.getExe pkgs.shuck) [
      "format"
      "--dialect"
      dialect
      "-"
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

      languages = {
        bash = shell "auto" // {
          filenames = [
            ".bash_aliases"
            ".bash_logout"
            ".bash_profile"
            ".bashrc"
            ".profile"
            "PKGBUILD"
            "APKBUILD"
          ];
        };
        zsh = shell "zsh" // {
          extensions = [ "zsh" ];
          filenames = [
            ".zlogin"
            ".zlogout"
            ".zprofile"
            ".zshenv"
            ".zshrc"
          ];
          grammar = "bash";
          comment_prefix = "#";
        };
        nushell = format (lib.getExe pkgs.nufmt) [ "--stdin" ];
        nix = format (lib.getExe pkgs.nixfmt) [ "-" ];
        python = format (lib.getExe pkgs.ruff) [
          "format"
          "--stdin-filename"
          "fresh.py"
          "-"
        ];
        rust = format (lib.getExe' pkgs.rustToolchain "rustfmt") [
          "--edition"
          "2024"
          "--emit"
          "stdout"
        ];
        toml = format (lib.getExe pkgs.tombi) [
          "format"
          "--offline"
          "--stdin-filename"
          "fresh.toml"
          "-"
        ];
        markdown = format (lib.getExe pkgs.panache) [
          "format"
          "--stdin-filename"
          "fresh.md"
        ];
        javascript = oxfmt "jsx" // {
          extensions = [
            "js"
            "jsx"
            "mjs"
            "cjs"
          ];
        };
        typescript = oxfmt "ts" // {
          extensions = [
            "ts"
            "mts"
            "cts"
          ];
        };
        tsx = oxfmt "tsx" // {
          extensions = [ "tsx" ];
          grammar = "typescript";
          comment_prefix = "//";
        };
        json = oxfmt "json";
        jsonc = oxfmt "jsonc";
        html = oxfmt "html";
        css = oxfmt "css";
        scss = oxfmt "scss";
        yaml = oxfmt "yaml";
      };

      lsp = {
        bash = [ shuck ];
        zsh = [ (shuck // { language_id_overrides.zsh = "shellscript"; }) ];
        nushell = [
          (server (lib.getExe config.programs.nushell.package) [ "--lsp" ])
          (server (lib.getExe pkgs.nu-lint) [ "--lsp" ])
        ];
        javascript = map (s: s // { language_id_overrides.jsx = "javascriptreact"; }) webServers;
        typescript = webServers;
        tsx = map (s: s // { language_id_overrides.tsx = "typescriptreact"; }) webServers;
        json = jsonServer;
        jsonc = jsonServer;
        html = [
          (server (lib.getExe' pkgs.vscode-langservers-extracted "vscode-html-language-server") [ "--stdio" ])
        ];
        css = cssServer;
        scss = cssServer;
        yaml = [ (server (lib.getExe pkgs.yaml-language-server) [ "--stdio" ]) ];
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
            auto_start = true;
            root_markers = [
              "flake.nix"
              ".git"
            ];
          }
        ];
        python = [
          (server (lib.getExe pkgs.ty) [ "server" ])
          (server (lib.getExe pkgs.ruff) [ "server" ])
        ];
        rust = [
          {
            command = lib.getExe' pkgs.rustToolchain "rust-analyzer";
            args = [ ];
            auto_start = true;
            root_markers = [ "Cargo.toml" ];
            initialization_options.check.command = "clippy";
          }
        ];
        toml = [ (server (lib.getExe pkgs.tombi) [ "lsp" ]) ];
      };
    };
  };
}
