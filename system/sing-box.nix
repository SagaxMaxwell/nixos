{
  services.sing-box = {
    enable = true;
    settings =
      builtins.fetchurl {
        url = "https://raw.githubusercontent.com/SagaxMaxwell/airport/main/airport-linux.json";
        sha256 = "sha256-OFSqBW5cinXjPxqxTP1itnnLFEQNuT+41xj79gIif/E=";
      }
      |> builtins.readFile
      |> builtins.fromJSON;
  };
}
