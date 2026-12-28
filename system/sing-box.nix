{
  services.sing-box = {
    enable = true;
    settings =
      builtins.fetchurl {
        url = "https://raw.githubusercontent.com/SagaxMaxwell/airport/f0b6644b4e3b81cf984af7291b917120b3622b85/airport-linux.json";
        sha256 = "sha256-wcFpPuWD8G25+NfbzAf6cwn8F/a5RrW0m79DJmfAZ6Q=";
      }
      |> builtins.readFile
      |> builtins.fromJSON;
  };
}
