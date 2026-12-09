{
  services.sing-box = {
    enable = true;
    settings =
      builtins.fetchurl {
        url = "https://raw.githubusercontent.com/SagaxMaxwell/airport/main/airport-linux.json";
        sha256 = "sha256-SLCJgF9cm5y7Ktjg1osqvbui8CbttdJ0V/CTTOiZs90=";
      }
      |> builtins.readFile
      |> builtins.fromJSON;
  };
}
