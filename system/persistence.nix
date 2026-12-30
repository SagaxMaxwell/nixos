{
  config,
  lib,
  ...
}:

{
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
    ++ lib.optional config.steamix.decky-loader.enable config.steamix.decky-loader.stateDir
    ++ lib.optional config.services.influxdb2.enable "/var/lib/influxdb2"
    ++ lib.optional config.services.scrutiny.enable "/var/lib/private/scrutiny"
    ++ lib.optional config.services.oxsshd.enable "/var/lib/oxssh"
    ++ lib.optional config.services.sing-box.enable "/var/lib/sing-box"
    ++ lib.optional config.services.netbird.enable config.services.netbird.clients.default.dir.state
    ++ lib.optional config.services.tribuchet-hub.enable "/var/cache/tribuchet/chunks"
    # DynamicUser stores state below /var/lib/private. Keep chunks, not in-flight builds.
    ++ lib.optional config.services.tribuchet-worker.enable "/var/lib/private/tribuchet/worker/chunks";
  };
}
