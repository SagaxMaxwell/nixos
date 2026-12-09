{ lib, pkgs, ... }:

let
  inherit (import ../flake.nix) nixConfig;
in
{
  imports = [
    ../hardware-configuration.nix
    (import ./disk.nix { })
    ./persistence.nix
  ];

  time.timeZone = "Asia/Shanghai";
  i18n.defaultLocale = "zh_CN.UTF-8";

  nix = {
    package = pkgs.lix;
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
        "pipe-operator"
        "auto-allocate-uids"
        "cgroups"
        "daemon-trust-override"
      ];
      use-xdg-base-directories = true;
      http3 = true;
      http2 = true;
      http-connections = 50;
      download-attempts = 10;
      initial-connect-timeout = 5;
      max-connect-timeout = 60;
      stalled-download-timeout = 300;
      keep-going = true;
      max-substitution-jobs = 32;
      substituters = lib.mkAfter nixConfig.extra-substituters;
      trusted-public-keys = lib.mkAfter nixConfig.extra-trusted-public-keys;
      require-sigs = true;
    };

    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 30d";
      randomizedDelaySec = "1h";
    };

    optimise = {
      automatic = true;
      dates = [ "weekly" ];
    };
  };

  boot = {
    loader = {
      systemd-boot = {
        enable = true;
        configurationLimit = 10;
      };
      efi.canTouchEfiVariables = true;
    };

    tmp.cleanOnBoot = true;
  };

  users.users.maxwell = {
    isNormalUser = true;
    description = "Maxwell";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
  };

  security = {
    sudo.enable = false;
    run0 = {
      enable = true;
      sudo-shim.enable = true;
    };
  };

  services = {
    openssh.enable = true;
    resolved.enable = true;
    chrony.enable = true;
  };

  networking = {
    hostName = "maxwells-nixos";
    networkmanager = {
      enable = true;
      wifi.backend = "iwd";
      wifi.powersave = false;
    };
    nftables.enable = true;
  };

  system.stateVersion = "26.11";
}
