{
  services.sing-box = {
    enable = true;
    settings =
      builtins.fetchurl {
        url = "https://raw.githubusercontent.com/SagaxMaxwell/airport/9fcdcc97b6447f823e231fa62c64a9eb5098c456/airport-linux.json";
        sha256 = "sha256-79X/TW3lM3jNXU9Gr5bUJaM7AaeqaWoMjseNzSVhkZk=";
      }
      |> builtins.readFile
      |> builtins.fromJSON;
  };
}
