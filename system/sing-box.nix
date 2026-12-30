{
  services.sing-box = {
    enable = true;
    settings =
      builtins.fetchurl {
        url = "https://raw.githubusercontent.com/SagaxMaxwell/airport/5a99bcc4751c316f7e9bca5a2added2e153875ea/airport-linux.json";
        sha256 = "sha256-v84QnGYWGNpqplivYlHYHILs8Soni9QuwzdaTAK1LCE=";
      }
      |> builtins.readFile
      |> builtins.fromJSON;
  };
}
