{
  config,
  lib,
  pkgs,
  ...
}:

{
  home.packages = [ pkgs.tabularis ];

  home.activation.tabularisSettings = lib.hm.dag.entryAfter [ "linkGeneration" ] (
    lib.hm.generators.mkImpureConfigMerger {
      inherit pkgs;
      format = "json";
      empty = "{}";
      jqOperation = "$dynamic * $static";
      path = "${config.xdg.configHome}/tabularis/config.json";
      staticSettings = (pkgs.formats.json { }).generate "tabularis-config.json" {
        followSystemTheme = true;
      };
    }
  );
}
