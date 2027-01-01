{ pkgs, ... }:

{
  home.packages = [
    pkgs.tix
    pkgs.nixfmt
    pkgs.nix-init
    pkgs.oxfmt
    pkgs.ruff
    pkgs.ty
    pkgs.uv
    pkgs.shuck
    pkgs.nu-lint
    pkgs.nufmt
    pkgs.rustToolchain
    pkgs.cargo-expand
    pkgs.cargo-nextest
    pkgs.cargo-llvm-cov
    pkgs.bugstalker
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
