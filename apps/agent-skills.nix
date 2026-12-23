{ inputs }:
{ config, lib, ... }:

let
  select =
    root: paths:
    lib.listToAttrs (
      map (
        path:
        let
          source = root + "/${path}";
        in
        assert lib.assertMsg (builtins.pathExists (source + "/SKILL.md")) "Missing SKILL.md at ${source}";
        lib.nameValuePair (baseNameOf path) source
      ) paths
    );

  compound = inputs.compound-engineering-skills + "/skills";
  compoundPaths = lib.filter (name: builtins.pathExists (compound + "/${name}/SKILL.md")) (
    builtins.attrNames (builtins.readDir compound)
  );

  skills = lib.mergeAttrsList [
    (select (inputs.kusold-skills + "/skills") [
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
    (select (inputs.agent-browser-skills + "/skills") [ "agent-browser" ])
    (select compound compoundPaths)
    (select (inputs.iuliandita-skills + "/skills") [
      "nixos"
      "shell-scripting"
      "code-review"
      "plan-review"
      "testing"
      "update-docs"
    ])
    (select (inputs.anthropic-plugin-dev + "/plugins/plugin-dev/skills") [
      "agent-development"
      "plugin-structure"
      "plugin-settings"
      "skill-development"
      "command-development"
      "hook-development"
      "mcp-integration"
    ])
  ];
in
{
  programs = {
    codex.skills = skills;
    claude-code.skills = skills;
    antigravity-cli.skills = skills;
  };

  home.file = lib.mapAttrs' (
    name: source:
    lib.nameValuePair "${config.programs.pi-coding-agent.configDir}/skills/${name}" {
      inherit source;
    }
  ) skills;
}
