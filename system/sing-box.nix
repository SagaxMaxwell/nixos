{
  services.sing-box = {
    enable = true;
    settings =
      builtins.fetchurl {
        url = "https://raw.githubusercontent.com/SagaxMaxwell/airport/3ad9487b157b2fc1b5f6a85a5f30307e8299070b/airport-linux.json";
        sha256 = "sha256-xC235I9yBBGgy3NsChkG3G7jgn+lXc0DGY5FqeaTpt0=";
      }
      |> builtins.readFile
      |> builtins.fromJSON;
  };
}
