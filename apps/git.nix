{
  config,
  lib,
  pkgs,
  ...
}:

{
  programs = {
    git = {
      enable = true;
      settings = {
        core.editor = lib.getExe config.programs.fresh-editor.package;
        diff.tool = "omnidiff";
        difftool.omnidiff.cmd = ''${lib.getExe pkgs.omnidiff} "$LOCAL" "$REMOTE"'';
        rerere.enabled = true;
        fetch.prune = true;
        merge.conflictStyle = "zdiff3";
        push.autoSetupRemote = true;
        user = {
          name = "maxwellsagax";
          email = "sagax.maxwell@gmail.com";
        };
      };
    };

    gh = {
      enable = true;
      gitCredentialHelper = {
        enable = true;
        hosts = [
          "https://github.com"
          "https://gist.github.com"
        ];
      };
    };
  };
}
