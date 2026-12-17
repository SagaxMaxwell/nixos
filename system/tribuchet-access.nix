{ config, ... }:

{
  networking.firewall.interfaces.${config.services.netbird.clients.default.interface}.allowedTCPPorts =
    [
      config.services.tribuchet-hub.port
    ];
}
