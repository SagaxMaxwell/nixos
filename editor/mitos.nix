{
  config,
  lib,
  pkgs,
  ...
}:

let
  toml = pkgs.formats.toml { };
in
{
  home = {
    packages = [ pkgs.mitos ];
    sessionVariables = {
      EDITOR = "ms";
      VISUAL = "ms";
    };
  };

  xdg.configFile = {
    "mitos/config.toml".source = toml.generate "mitos-config.toml" {
      theme = "base16_terminal";
      editor = {
        line-number = "relative";
        icons = true;
        restore-session = true;

        bufferline.show = "multiple";
        rainbow-brackets.enable = true;
        files.persistent-undo = true;
        completion.trigger-delay = 150;

        cursor.highlight-line = true;
        cursor.shape = {
          insert = "bar";
          select = "underline";
        };

        indent-guides.render = true;
        search.highlight = "persistent";
        lsp.inlay-hints.enable = true;

        diagnostics.inline = {
          cursor-line = "hint";
          other-lines = "error";
        };

        inline-blame.show = "cursor-line";
        file-picker.hidden = false;
        soft-wrap.enable = true;
      };

      terminal.true-color = true;
    };

    "mitos/languages.toml".source = toml.generate "mitos-languages.toml" {
      language-server = {
        tix = {
          command = lib.getExe pkgs.tix;
          args = [ "lsp" ];
        };

        panache = {
          command = lib.getExe pkgs.panache;
          args = [ "lsp" ];
        };

        shuck = {
          command = lib.getExe pkgs.shuck;
          args = [ "server" ];
        };
        nu-lsp.command = lib.getExe config.programs.nushell.package;
        nu-lint.command = lib.getExe pkgs.nu-lint;

        ty.command = lib.getExe pkgs.ty;
        ruff.command = lib.getExe pkgs.ruff;
        rust-analyzer = {
          command = lib.getExe' pkgs.rustToolchain "rust-analyzer";
          config.check.command = "clippy";
        };
        tombi.command = lib.getExe pkgs.tombi;
        vscode-json-language-server.command = lib.getExe pkgs.vscode-json-languageserver;
        vscode-css-language-server.command = lib.getExe' pkgs.vscode-langservers-extracted "vscode-css-language-server";
        vscode-html-language-server.command = lib.getExe' pkgs.vscode-langservers-extracted "vscode-html-language-server";
        yaml-language-server.command = lib.getExe pkgs.yaml-language-server;
        oxfmt-language-server.command = lib.getExe pkgs.oxfmt;
        oxlint-language-server = {
          command = lib.getExe pkgs.oxlint;
          config.oxc_language_server.fixKind = "safe_fix";
        };
        vtsls.command = lib.getExe pkgs.vtsls;
      };

      language =
        let
          webLanguage = name: {
            inherit name;
            auto-format = true;
            language-servers = [
              {
                name = "oxfmt-language-server";
                only-features = [ "format" ];
              }
              "oxlint-language-server"
              {
                name = "vtsls";
                except-features = [ "format" ];
              }
            ];
            code-actions-on-save = [ "source.fixAll.oxc" ];
          };

          oxfmtLanguage = name: {
            inherit name;
            auto-format = true;
            formatter = {
              command = lib.getExe pkgs.oxfmt;
              args = [
                "--stdin-filepath"
                "%{buffer_name}"
              ];
            };
          };
        in
        [
          {
            name = "bash";
            auto-format = true;
            language-servers = [ "shuck" ];
          }
          {
            name = "nu";
            auto-format = true;
            formatter = {
              command = lib.getExe pkgs.nufmt;
              args = [ "--stdin" ];
            };
          }
          {
            name = "nix";
            auto-format = true;
            language-servers = [ "tix" ];
            formatter = {
              command = lib.getExe pkgs.nixfmt;
              args = [ "-" ];
            };
          }
          {
            name = "python";
            auto-format = true;
            language-servers = [
              {
                name = "ruff";
                except-features = [ "hover" ];
              }
              "ty"
            ];
            code-actions-on-save = [
              "source.organizeImports"
              "source.fixAll.ruff"
            ];
          }
          {
            name = "toml";
            auto-format = true;
            language-servers = [ "tombi" ];
          }
          {
            name = "markdown";
            auto-format = true;
            language-servers = [ "panache" ];
          }
          (
            (webLanguage "javascript")
            // {
              debugger.command = lib.getExe pkgs.vscode-js-debug;
            }
          )
          (webLanguage "jsx")
          (webLanguage "typescript")
          (webLanguage "tsx")
          (oxfmtLanguage "json")
          (oxfmtLanguage "jsonc")
          (
            (oxfmtLanguage "html")
            // {
              language-servers = [ "vscode-html-language-server" ];
            }
          )
          (oxfmtLanguage "css")
          (oxfmtLanguage "scss")
          (oxfmtLanguage "yaml")
        ]
        ++ lib.optional pkgs.stdenv.hostPlatform.isDarwin {
          name = "rust";
          language-servers = [ "rust-analyzer" ];
          debugger = {
            name = "lldb-dap";
            command = "/usr/bin/xcrun";
            args = [ "lldb-dap" ];
          };
        }
        ++ lib.optional pkgs.stdenv.hostPlatform.isLinux {
          name = "rust";
          language-servers = [ "rust-analyzer" ];
          debugger = {
            name = "bugstalker";
            command = lib.getExe pkgs.bugstalker;
            transport = "stdio";
            args = [ "--dap-local" ];
            templates = [
              {
                name = "binary";
                request = "launch";
                completion = [
                  {
                    name = "binary";
                    completion = "filename";
                  }
                ];
                args.program = "{0}";
              }
            ];
          };
        };
    };
  };
}
