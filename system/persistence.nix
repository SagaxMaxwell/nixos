{
  config,
  lib,
  pkgs,
  utils,
  ...
}:

let
  device = config.fileSystems."/".device;
  deviceUnit = "${utils.escapeSystemdPath device}.device";
  storage = config.disko.devices.bcachefs_filesystems.maxwells-nixos;
  resetRoot = pkgs.writeShellApplication {
    name = "reset-bcachefs-root";
    runtimeInputs = [
      config.boot.bcachefs.package
      pkgs.coreutils
      pkgs.util-linux
    ];
    text = builtins.readFile ./reset-bcachefs-root.sh;
  };
in
{
  boot.initrd.systemd = {
    storePaths = [ resetRoot ];
    services = lib.mkMerge [
      (lib.mkIf (storage.passwordFile == null) (
        lib.genAttrs
          [
            "unlock-bcachefs--"
            "unlock-bcachefs-home"
            "unlock-bcachefs-nix"
            "unlock-bcachefs-persist"
          ]
          (_: {
            # Skip unlock probes for unencrypted storage.
            serviceConfig.ExecCondition = lib.mkForce (lib.getExe' pkgs.coreutils "false");
          })
      ))
      {
        reset-bcachefs-root = {
          description = "Reset the Bcachefs root subvolume";
          requires = [ deviceUnit ];
          after = [ deviceUnit ];
          before = [ "sysroot.mount" ];
          requiredBy = [ "sysroot.mount" ];
          unitConfig = {
            DefaultDependencies = false;
            ConditionKernelCommandLine = "!maxwell.keep-root";
          };
          serviceConfig = {
            Type = "oneshot";
            RuntimeDirectory = "bcachefs-reset";
            RuntimeDirectoryMode = "0700";
            ExecStart = "${lib.getExe resetRoot} ${device}";
          };
        };
      }
    ];
  };

  users = {
    mutableUsers = false;
    users.maxwell = {
      uid = 1000;
      hashedPasswordFile = "/persist/secrets/maxwell-password";
    };
  };

  environment.persistence."/persist" = {
    hideMounts = true;
    files = [
      "/etc/machine-id"
      "/etc/ssh/ssh_host_ed25519_key"
      "/etc/ssh/ssh_host_ed25519_key.pub"
      "/etc/ssh/ssh_host_rsa_key"
      "/etc/ssh/ssh_host_rsa_key.pub"
    ];
    directories = [
      {
        directory = "/etc/NetworkManager/system-connections";
        mode = "0700";
      }
      "/etc/nixos"
      "/var/lib/NetworkManager"
      "/var/lib/bluetooth"
      "/var/lib/chrony"
      "/var/lib/containerd"
      "/var/lib/containers"
      "/var/lib/flatpak"
      "/var/lib/fwupd"
      "/var/lib/iwd"
      "/var/lib/nixos"
      "/var/lib/systemd/timers"
      "/var/log"
    ]
    ++ lib.optionals config.services.sing-box.enable [
      {
        directory = "/var/lib/sing-box";
        user = "sing-box";
        group = "sing-box";
        mode = "0700";
      }
    ]
    ++ lib.optionals config.services.netbird.enable [
      {
        directory = config.services.netbird.clients.default.dir.state;
        mode = "0700";
      }
    ];
  };
}
