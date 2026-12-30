{
  services.sing-box = {
    enable = true;
    settings =
      builtins.fetchurl {
        url = "https://raw.githubusercontent.com/SagaxMaxwell/airport/f86d24aae5f3d50373e17bbdb58d01e009eb3238/airport-linux.json";
        sha256 = "sha256-npNbfxzsyxo4zcR1b/foanKIj5a3orFvGQEwRs9m0zw=";
      }
      |> builtins.readFile
      |> builtins.fromJSON;
  };
}
