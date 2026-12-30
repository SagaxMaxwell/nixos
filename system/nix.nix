{
  lib,
  ...
}:

{
  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
        "pipe-operators"
        "auto-allocate-uids"
        "cgroups"
      ];
      use-xdg-base-directories = true;
      min-free = 8589934592;
      max-free = 21474836480;
      http3 = true;
      http2 = true;
      http-connections = 50;
      filetransfer-retry-attempts = 10;
      connect-timeout = 60;
      stalled-download-timeout = 300;
      keep-going = true;
      max-jobs = "auto";
      cores = 0;
      max-substitution-jobs = 32;
      substituters = lib.mkAfter [
        "https://cache.lantian.pub/lantian"
        "https://nix-community.cachix.org"
        "https://cache.numtide.com"
      ];
      trusted-public-keys = lib.mkAfter [
        "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      ];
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
      dates = [ "Wed *-*-* 03:15:00" ];
    };
  };

  systemd.services.nix-daemon.serviceConfig.TasksMax = "infinity";

  nixpkgs.config = {
    allowUnfree = true;
    permittedInsecurePackages = [ "ventoy-1.1.18" ];
  };

  # Run dynamically linked binaries that are not packaged for Nix.
  programs.nix-ld.enable = true;
}
