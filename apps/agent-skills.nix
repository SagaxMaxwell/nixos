{ inputs }:
{ config, lib, ... }:

let
  selectSkills =
    root: paths:
    map (
      path:
      let
        source = root + "/${path}";
      in
      assert lib.assertMsg (builtins.pathExists (source + "/SKILL.md")) "Missing SKILL.md at ${source}";
      lib.nameValuePair (builtins.baseNameOf path) source
    ) paths;

  compoundRoot = inputs.compound-engineering-skills + "/skills";
  compoundSkills = builtins.filter (name: builtins.pathExists (compoundRoot + "/${name}/SKILL.md")) (
    builtins.attrNames (builtins.readDir compoundRoot)
  );

  entries = lib.concatLists [
    (selectSkills (inputs.kusold-skills + "/skills") [
      "defuddle"
      "simplified-technical"
      "skill-writing"
      "vja-vikunja"
      "languages/nix/nix-dendritic-flake"
      "languages/nix/nix-flake-parts"
      "languages/nix/nix-module-options"
      "llm-wiki/wiki-ingest"
      "llm-wiki/wiki-lint"
      "llm-wiki/wiki-query"
      "software-development/architectural-decision-records"
      "software-development/jujutsu"
    ])
    (selectSkills (inputs.agent-browser-skills + "/skills") [ "agent-browser" ])
    (selectSkills compoundRoot compoundSkills)
    (selectSkills (inputs.iuliandita-skills + "/skills") [
      "nixos"
      "shell-scripting"
      "code-review"
      "plan-review"
      "testing"
      "update-docs"
    ])
  ];

  names = map (entry: entry.name) entries;
  skills =
    assert lib.assertMsg (lib.allUnique names) "Duplicate skill name";
    builtins.listToAttrs entries;

  piSkillsDir = "${config.programs.pi-coding-agent.configDir}/skills";
in
{
  programs = {
    codex.skills = skills;
    antigravity-cli.skills = skills;
  };

  home.file = lib.mapAttrs' (
    name: source: lib.nameValuePair "${piSkillsDir}/${name}" { inherit source; }
  ) skills;
}
