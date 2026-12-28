{
  services.sing-box = {
    enable = true;
    settings =
      builtins.fetchurl {
        url = "https://raw.githubusercontent.com/SagaxMaxwell/airport/d4fd0e53512720d23b081faf59a2599777646b14/airport-linux.json";
        sha256 = "sha256-mFZi8Mi5m4RDiNA2qjY4yFIxR/T3kiYG6Y88Luax8iM=";
      }
      |> builtins.readFile
      |> builtins.fromJSON;
  };
}
