{
  config,
  lib,
  pkgs,
  ...
}:

let
  hub = config.services.tribuchet-hub;
  worker = config.services.tribuchet-worker;
  tlsDir = "${hub.configDir}/ca";
  workerKey = "${hub.configDir}/worker.key";
in
{
  environment.systemPackages = [ pkgs.tribuchet ];

  services = {
    tribuchet-hub = {
      enable = true;
      configDir = lib.mkDefault "/persist/tribuchet";

      externalBuilders = {
        enable = true;
        systems = [ "x86_64-linux" ];
      };
    };

    tribuchet-worker = {
      enable = true;
      keyFile = workerKey;
      settings = {
        hub = lib.mkDefault "https://${config.networking.hostName}:${toString hub.port}";
        ca-cert = lib.mkDefault "${hub.configDir}/ca.crt";
        cert = "${hub.configDir}/worker.crt";
      };
    };
  };

  systemd.services = {
    tribuchet-hub.serviceConfig.TasksMax = "infinity";
    tribuchet-worker.serviceConfig.TasksMax = "infinity";
    "tribuchet-agent@".serviceConfig.TasksMax = "infinity";

    tribuchet-hub.unitConfig.ConditionPathExists = [
      "${tlsDir}/ca.crt"
      "${tlsDir}/hub.crt"
      "${tlsDir}/hub.key"
    ];
    tribuchet-worker.unitConfig.ConditionPathExists = [
      worker.settings.ca-cert
      "${hub.configDir}/worker.crt"
      workerKey
    ];
  };
}
