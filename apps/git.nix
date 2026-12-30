{
  lib,
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.hunk
    pkgs.gitlogue
  ];

  programs = {
    git = {
      enable = true;
      settings = {
        core.editor = lib.getExe pkgs.mitos;
        diff.tool = "omnidiff";
        difftool.omnidiff.cmd = ''${lib.getExe pkgs.omnidiff} "$LOCAL" "$REMOTE"'';
        init.defaultBranch = "main";
        pull.ff = "only";
        branch.sort = "-committerdate";
        rebase.autoSquash = true;
        diff.algorithm = "histogram";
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
      settings = {
        editor = lib.getExe pkgs.mitos;
        git_protocol = "https";
      };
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
