{ pkgs, ... }:

{
  home.packages = [ pkgs.tabularis ];

  xdg.configFile."tabularis/config.json".source =
    (pkgs.formats.json { }).generate "tabularis-config.json"
      {
        followSystemTheme = true;
      };
}
