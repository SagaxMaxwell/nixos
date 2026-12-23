{
  services = {
    journald.settings.Journal = {
      Storage = "persistent";
      SystemMaxUse = "1G";
      MaxRetentionSec = "30day";
    };

    scrutiny = {
      enable = true;
      settings.web = {
        listen = {
          host = "127.0.0.1";
          port = 8082;
        };
        influxdb.host = "127.0.0.1";
      };
    };
    influxdb2.settings.http-bind-address = "127.0.0.1:8086";
  };
}
