{ config, lib, ... }:

{
  services.ringboard.wayland.enable = true;

  systemd.user.services.ringboard-server = {
    after = lib.mkForce [ ];
    wantedBy = lib.mkForce [ "default.target" ];
  };

  systemd.user.services.ringboard-listener = {
    after = lib.mkForce [
      "ringboard-server.service"
      "umbriel-session.target"
    ];
    bindsTo = lib.mkForce [ ];
    partOf = [ "umbriel-session.target" ];
    wantedBy = lib.mkForce [ "umbriel-session.target" ];

    # Run the Wayland listener directly.
    script = lib.mkForce "";
    serviceConfig.ExecStart = lib.getExe' config.services.ringboard.wayland.package "ringboard-wayland";
    environment.RUST_LOG = lib.mkForce "warn";
  };
}
