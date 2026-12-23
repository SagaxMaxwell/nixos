{ pkgs, ... }:

{
  home.packages = [
    pkgs.tix
    pkgs.nixfmt
    pkgs.oxfmt
    pkgs.ruff
    pkgs.ty
    pkgs.uv
    pkgs.rustup
    pkgs.opengrep
    pkgs.omnidiff
    pkgs.rgx
    pkgs.zed-delta
  ];

  programs = {
    bun.enable = true;
    devenv = {
      enable = true;
      enableNushellIntegration = true;
    };
  };
}
