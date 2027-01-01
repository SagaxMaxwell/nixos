{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:

let
  inherit (osConfig.fonts.fontconfig.defaultFonts) monospace;

  lspBinary = package: argument: {
    path = lib.getExe package;
    arguments = [ argument ];
  };

  cssBinary = {
    path = lib.getExe' pkgs.vscode-langservers-extracted "vscode-css-language-server";
    arguments = [ "--stdio" ];
  };

  oxfmtLanguage = languageServer: {
    language_servers = [
      languageServer
      "oxfmt"
    ];
    formatter.language_server.name = "oxfmt";
  };

  webLanguage = {
    language_servers = [
      "vtsls"
      "oxlint"
      "oxfmt"
    ];
    formatter.language_server.name = "oxfmt";
    code_actions_on_format = {
      "source.organizeImports" = true;
      "source.fixAll.oxc" = true;
    };
  };
in
{
  programs.zed-editor = {
    enable = true;
    mutableUserSettings = false;
    mutableUserTasks = false;
    mutableUserDebug = false;

    userDebug = [
      {
        label = "Rust · Build and debug";
        adapter = "bugstalker-dap";
        request = "launch";

        build = {
          command = "cargo";
          args = [ "build" ];
        };
      }
    ];

    userTasks = [
      {
        label = "Rust · Check workspace";
        command = lib.getExe' pkgs.rustToolchain "cargo";
        args = [
          "clippy"
          "--workspace"
          "--all-targets"
        ];
        cwd = "$ZED_WORKTREE_ROOT";
      }
      {
        label = "Rust · Test workspace";
        command = lib.getExe' pkgs.rustToolchain "cargo";
        args = [
          "test"
          "--workspace"
        ];
        cwd = "$ZED_WORKTREE_ROOT";
      }
      {
        label = "Nix · Check flake";
        command = "nix";
        args = [
          "flake"
          "check"
          "--no-build"
          "--no-write-lock-file"
        ];
        cwd = "$ZED_WORKTREE_ROOT";
      }
    ];

    userSettings = {
      helix_mode = true;

      theme = {
        mode = "system";
        light = "GitHub Dark Dimmed";
        dark = "IR Black";
      };

      terminal = {
        shell.program = lib.getExe config.programs.nushell.package;
        font_family = builtins.head monospace;
        font_fallbacks = builtins.tail monospace;
      };

      # CC is 80% opacity in RGBA.
      theme_overrides =
        let
          surfaces = background: {
            inherit background;
            "title_bar.background" = background;
            "title_bar.inactive_background" = background;
            "status_bar.background" = background;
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
        in
        {
          "GitHub Dark Dimmed" = surfaces "#212830cc";
          "IR Black" = surfaces "#000000cc";
        };

      auto_install_extensions = {
        bugstalker-dap = true;
        github-theme = true;
        html = true;
        scss = true;
        ir-black = true;
        nix = true;
        nu = true;
        nu-lint = true;
        oxc = true;
        panache-language-server = true;
        tombi = true;
      };

      # The extension defaults to --dap, but BugStalker 0.4.7 uses --dap-local for stdio.
      dap.bugstalker-dap = {
        binary = lib.getExe pkgs.bugstalker;
        args = [ "--dap-local" ];
      };
      diagnostics.inline.enabled = true;
      inlay_hints.enabled = true;
      autosave = "on_window_change";
      format_on_save = "on";

      lsp = {
        # Zed registers Bash and Zsh through its Shell Script adapter.
        bash-language-server.binary = lspBinary pkgs.shuck "server";
        nu.binary = lspBinary config.programs.nushell.package "--lsp";
        nu-lint.binary = lspBinary pkgs.nu-lint "--lsp";
        vtsls.binary = lspBinary pkgs.vtsls "--stdio";
        vscode-html-language-server.binary = {
          path = lib.getExe' pkgs.vscode-langservers-extracted "vscode-html-language-server";
          arguments = [ "--stdio" ];
        };
        vscode-css-language-server.binary = cssBinary;
        scss-lsp.binary = cssBinary;
        yaml-language-server.binary = lspBinary pkgs.yaml-language-server "--stdio";
        json-language-server.binary = lspBinary pkgs.vscode-json-languageserver "--stdio";

        # Use the Nix extension's nil entry to launch Tix.
        nil.binary = lspBinary pkgs.tix "lsp";
        rust-analyzer = {
          binary.path = lib.getExe' pkgs.rustToolchain "rust-analyzer";
          initialization_options.check.command = "clippy";
        };
        oxfmt.binary = lspBinary pkgs.oxfmt "--lsp";
        oxlint = {
          initialization_options.settings.fixKind = "safe_fix";
          binary = lspBinary pkgs.oxlint "--lsp";
        };
        panache-language-server.binary = lspBinary pkgs.panache "lsp";
        ruff.binary = lspBinary pkgs.ruff "server";
        ty.binary = lspBinary pkgs.ty "server";
        tombi.binary = lspBinary pkgs.tombi "lsp";
      };

      languages = {
        Rust = {
          language_servers = [ "rust-analyzer" ];
          formatter.language_server.name = "rust-analyzer";
        };
        JSON = oxfmtLanguage "json-language-server";
        JSONC = oxfmtLanguage "json-language-server";
        HTML = oxfmtLanguage "vscode-html-language-server";
        CSS = oxfmtLanguage "vscode-css-language-server";
        SCSS = oxfmtLanguage "scss-lsp";
        YAML = oxfmtLanguage "yaml-language-server";
        JavaScript = webLanguage;
        JSX = webLanguage;
        TypeScript = webLanguage;
        TSX = webLanguage;
        "Shell Script" = {
          language_servers = [ "bash-language-server" ];
          formatter.language_server.name = "bash-language-server";
        };
        Nu = {
          language_servers = [
            "nu"
            "nu-lint"
          ];
          formatter.external = {
            command = lib.getExe pkgs.nufmt;
            arguments = [ "--stdin" ];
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
          formatter.language_server.name = "ruff";
          code_actions_on_format = {
            "source.organizeImports.ruff" = true;
            "source.fixAll.ruff" = true;
          };
        };
      };
    };
  };

  xdg.mimeApps =
    let
      associations = lib.genAttrs [
        "text/x-nix"
        "text/plain"
        "text/markdown"
      ] (_: [ "dev.zed.Zed.desktop" ]);
    in
    {
      associations.added = associations;
      defaultApplications = associations;
    };
}
