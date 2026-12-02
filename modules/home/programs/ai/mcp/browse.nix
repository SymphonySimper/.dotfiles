{
  config,
  lib,
  aiPkgs,
  ...
}:
let
  cfg = config.programs.ai.mcp;
in
{
  options.programs.ai.mcp.browse = {
    enable = lib.mkEnableOption "OpenCode Browse";
  };

  config = lib.mkIf (cfg.enable && cfg.browse.enable && config.programs.chromium.enable) {
    home.packages = [ aiPkgs.opencode-browse ];

    programs.mcp.servers.browse = {
      command = lib.getExe' aiPkgs.opencode-browse "browse";
      args = [ "mcp" ];
    };

    programs.chromium.extensions = [
      { id = "mfnicocicmmlkpjnaffgihfjhdgjkdjg"; } # browse
    ];

    programs.ai.context = ''
      ## Browser
      - When I say "my browser", use the `browse` MCP server: it drives my real Chromium with my logins and tabs. Don't use a built-in or preview browser for it.
    '';
  };
}
