{
  diskDevice ? "/dev/disk/by-id/SET-INSTALL-DISK",
  ...
}:

{
  boot.supportedFilesystems.btrfs = false;

  disko = {
    checkScripts = true;
    devices = {
      disk.system = {
        type = "disk";
        device = diskDevice;
        content = {
          type = "gpt";
          partitions = {
            ESP = {
              type = "EF00";
              size = "2G";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = [ "umask=0077" ];
              };
            };
            storage = {
              size = "100%";
              content = {
                type = "bcachefs";
                filesystem = "maxwells-nixos";
              };
            };
          };
        };
      };

      bcachefs_filesystems.maxwells-nixos = {
        type = "bcachefs_filesystem";
        extraFormatArgs = [ "--compression=zstd:1" ];
        subvolumes = {
          root.mountpoint = "/";
          home.mountpoint = "/home";
          nix.mountpoint = "/nix";
          persist.mountpoint = "/persist";
        };
      };
    };
  };

  services = {
    bcachefs.autoScrub = {
      enable = true;
      fileSystems = [ "/persist" ];
    };

    udev.extraRules = ''
      ACTION=="add|change", SUBSYSTEM=="block", ENV{DEVTYPE}=="disk", KERNEL=="nvme*n*", TEST=="queue/scheduler", ATTR{queue/scheduler}="none"
    '';
  };
}
