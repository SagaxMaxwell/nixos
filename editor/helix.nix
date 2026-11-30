{ lib, pkgs, ... }:

{
  programs.helix = {
    enable = true;
    extraPackages = [ pkgs.wl-clipboard-rs ];

    settings = {
      theme = "base16_terminal";

      editor = {
        true-color = true;
        line-number = "relative";
        cursorline = true;

        end-of-line-diagnostics = "hint";
        inline-diagnostics.cursor-line = "warning";

        statusline = {
          right = [
            "diagnostics"
            "separator"
            "selections"
            "register"
            "position"
            "file-encoding"
            "file-line-ending"
            "file-type"
          ];
          separator = "💤";

          mode = {
            normal = "🦄";
            insert = "🐣";
            select = "🐧";
          };
        };

        lsp.display-inlay-hints = true;

        cursor-shape = {
          insert = "bar";
          select = "underline";
        };

        file-picker.hidden = false;

        gutters = [
          "diff"
          "diagnostics"
          "line-numbers"
          "spacer"
        ];

        soft-wrap = {
          enable = true;
          wrap-indicator = "";
        };
      };
    };

    languages = {
      language = [
        {
          name = "nix";
          auto-format = true;
          language-servers = [ "tix" ];
          formatter.command = lib.getExe pkgs.nixfmt;
        }
        {
          name = "python";
          language-servers = [
            "ty"
            "ruff"
          ];
        }
        {
          name = "toml";
          language-servers = [ "tombi" ];
        }
      ];

      language-server = {
        tix = {
          command = lib.getExe pkgs.tix;
          args = [ "lsp" ];
        };
        ty.command = lib.getExe pkgs.ty;
        ruff.command = lib.getExe pkgs.ruff;
        rust-analyzer.command = lib.getExe pkgs.rust-analyzer;
        tombi.command = lib.getExe pkgs.tombi;
      };
    };
  };
}
