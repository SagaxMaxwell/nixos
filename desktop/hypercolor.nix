{ lib, ... }:

{
  services.hypercolor = {
    enable = true;
    autoStart = false;
  };

  systemd.user.services.hypercolor = {
    after = lib.mkForce [
      "dbus.socket"
      "umbriel-session.target"
    ];
    wants = lib.mkForce [ ];
    partOf = [ "umbriel-session.target" ];
    wantedBy = [ "umbriel-session.target" ];
  };
}
