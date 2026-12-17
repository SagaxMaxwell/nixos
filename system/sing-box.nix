{
  services.sing-box = {
    enable = true;
    settings =
      builtins.fetchurl {
        url = "https://raw.githubusercontent.com/SagaxMaxwell/airport/821b3c14f5619c9b2fee31bc0e28c2b9fdfa147d/airport-linux.json";
        sha256 = "sha256-kX2+fU8WV4I0IMDOIvgYDlV8i47uilX4WDNCN42MkII=";
      }
      |> builtins.readFile
      |> builtins.fromJSON;
  };
}
