{
  config,
  lib,
  pkgs,
  ...
}:

let
  authenticatedServers = {
    nia = {
      url = "https://apigcp.trynia.ai/mcp";
      token = "NIA_API_KEY";
    };
    github = {
      url = "https://api.githubcopilot.com/mcp/";
      token = "GITHUB_MCP_TOKEN";
    };
  };

  authenticatedCommands = lib.mapAttrs (name: { url, token }: {
    command = lib.getExe (
      pkgs.writeShellApplication {
        name = "mcp-${name}";
        runtimeInputs = [ pkgs.mcp-proxy ];
        text = ''
          export API_ACCESS_TOKEN="''${${token}:?Set ${token} before launching the MCP client}"
          exec mcp-proxy --transport streamablehttp ${lib.escapeShellArg url}
        '';
      }
    );
  }) authenticatedServers;
in
{
  programs = {
    mcp = {
      enable = true;
      servers = {
        mcp-nixos.command = lib.getExe pkgs.mcp-nixos;
        parallel.url = "https://mcp.parallel.ai/mcp";
      }
      // authenticatedCommands;
    };

    codex.settings.mcp_servers = lib.mkIf config.programs.codex.enable (
      lib.mapAttrs (name: { token, ... }: {
        inherit (authenticatedCommands.${name}) command;
        env_vars = [ token ];
      }) authenticatedServers
    );
  };
}
