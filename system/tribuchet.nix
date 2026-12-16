{
  config,
  pkgs,
  ...
}:

let
  hub = config.services.tribuchet-hub;
  netbird = config.services.netbird.clients.default;
  tlsDir = "${hub.configDir}/ca";
  workerKey = "${hub.configDir}/worker.key";
in
{
  environment.systemPackages = [ pkgs.tribuchet ];

  services = {
    tribuchet-hub = {
      enable = true;
      configDir = "/persist/tribuchet";
    };

    tribuchet-worker = {
      enable = true;
      keyFile = workerKey;
      settings = {
        hub = "https://${config.networking.hostName}:${toString hub.port}";
        ca-cert = "${hub.configDir}/ca.crt";
        cert = "${hub.configDir}/worker.crt";
      };
    };
  };

  networking.firewall.interfaces.${netbird.interface}.allowedTCPPorts = [ hub.port ];

  systemd.services = {
    tribuchet-hub.unitConfig.ConditionPathExists = [
      "${tlsDir}/ca.crt"
      "${tlsDir}/hub.crt"
      "${tlsDir}/hub.key"
    ];
    tribuchet-worker.unitConfig.ConditionPathExists = [
      "${hub.configDir}/ca.crt"
      "${hub.configDir}/worker.crt"
      workerKey
    ];
  };
}
