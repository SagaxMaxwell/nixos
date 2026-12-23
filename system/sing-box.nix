{
  services.sing-box = {
    enable = true;
    settings =
      builtins.fetchurl {
        url = "https://raw.githubusercontent.com/SagaxMaxwell/airport/e2a51dd17087437b345e3c7001bc7bcc51e6093f/airport-linux.json";
        sha256 = "sha256-PMZ3feLfLZIuHQux9+1bd0cSSWz2BaD68IZpw3teFJk=";
      }
      |> builtins.readFile
      |> builtins.fromJSON;
  };
}
