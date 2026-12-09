{
  config,
  lib,
  pkgs,
  ...
}:

let
  storage = config.disko.devices.bcachefs_filesystems.maxwells-nixos;
in
{
  boot.initrd.systemd.services = lib.mkIf (storage.passwordFile == null) (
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
  );

  users = {
    mutableUsers = false;
    users.maxwell = {
      uid = 1000;
      hashedPasswordFile = "/persist/secrets/maxwell-password";
    };
  };

  boot.initrd.eyd = {
    enable = true;
    retain = 0;
    keep = [
      "/etc/NetworkManager/system-connections"
      "/etc/ssh"
      "/home"
      "/persist"
      "/root"
      "/var/lib/NetworkManager"
      "/var/lib/bluetooth"
      "/var/lib/chrony"
      "/var/lib/containerd"
      "/var/lib/containers"
      "/var/lib/flatpak"
      "/var/lib/fwupd"
      "/var/lib/iwd"
      "/var/lib/systemd/timers"
      "/var/log"
    ]
    ++ lib.optional config.services.sing-box.enable "/var/lib/sing-box"
    ++ lib.optional config.services.netbird.enable config.services.netbird.clients.default.dir.state;
  };
}
