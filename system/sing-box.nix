{
  config,
  lib,
  pkgs,
  ...
}:

let
  airportURL = "https://api.github.com/repos/SagaxMaxwell/airport/contents/airport-linux.json?ref=main";
  refreshConfig = pkgs.writeShellApplication {
    name = "sing-box-refresh-config";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.curl
      config.services.sing-box.package
    ];
    text = ''
      tokenFile=/etc/airport/github-token
      configFile="$CONFIGURATION_DIRECTORY/config.json"

      if [[ -s "$tokenFile" ]]; then
        umask 077
        candidate=$(mktemp "$CONFIGURATION_DIRECTORY/.airport.XXXXXXXX")
        trap 'rm -f -- "$candidate"' EXIT

        if printf 'Authorization: Bearer %s\n' "$(<"$tokenFile")" |
          curl --fail --silent --show-error --max-time 15 \
            --header @- --header 'Accept: application/vnd.github.raw+json' \
            --output "$candidate" ${lib.escapeShellArg airportURL} &&
          sing-box -D "$STATE_DIRECTORY" -c "$candidate" check >/dev/null 2>&1; then
          chown root:sing-box "$candidate"
          chmod 0440 "$candidate"
          mv -fT -- "$candidate" "$configFile"
          exit 0
        fi
        echo "Could not download or validate airport-linux.json." >&2
      else
        echo "Missing GitHub token at $tokenFile." >&2
      fi

      if [[ -s "$configFile" ]]; then
        echo "Using the last installed sing-box configuration." >&2
      else
        echo "No installed sing-box configuration is available." >&2
        exit 1
      fi
    '';
  };
in
{
  services.sing-box.enable = true;

  systemd.services.sing-box.serviceConfig.ExecStartPre = "+${lib.getExe refreshConfig}";
}
