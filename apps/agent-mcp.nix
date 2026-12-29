{
  config,
  lib,
  pkgs,
  ...
}:

let
  # Expose authenticated HTTP servers as stdio for all clients.
  tokenProxy = name: tokenEnv: url: {
    inherit tokenEnv;
    command = lib.getExe (
      pkgs.writeShellApplication {
        name = "mcp-${name}";
        runtimeInputs = [ pkgs.mcp-proxy ];
        text = ''
          export API_ACCESS_TOKEN="''${${tokenEnv}:?Set ${tokenEnv} before launching the MCP client}"
          exec mcp-proxy --transport streamablehttp ${lib.escapeShellArg url}
        '';
      }
    );
  };

  authenticatedServers = {
    nia = tokenProxy "nia" "NIA_API_KEY" "https://apigcp.trynia.ai/mcp";
    github = tokenProxy "github" "GITHUB_MCP_TOKEN" "https://api.githubcopilot.com/mcp/";
  };
in
{
  programs = {
    mcp = {
      enable = true;
      servers = {
        mcp-nixos.command = lib.getExe pkgs.mcp-nixos;
        kitesurf = {
          command = lib.getExe pkgs.chrome-devtools-mcp;
          args = [
            "--wsEndpoint=wss://kitesurf.dev/devtools/browser"
            "--no-usage-statistics"
            "--no-performance-crux"
          ];
          env.CHROME_DEVTOOLS_MCP_NO_UPDATE_CHECKS = "1";
        };

        parallel.url = "https://mcp.parallel.ai/mcp";
      }
      // lib.mapAttrs (_: server: { inherit (server) command; }) authenticatedServers;
    };

    codex.settings.mcp_servers = lib.mkIf config.programs.codex.enable (
      lib.mapAttrs (_: server: {
        inherit (server) command;
        env_vars = [ server.tokenEnv ];
      }) authenticatedServers
    );
  };
}
