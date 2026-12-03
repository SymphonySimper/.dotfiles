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
      - Enter text with `locator.fill(text)`, never `type`, `insertText` or `pressSequentially`. `\n` adds a line break without sending.
      - When I say "takeover" or "use my <site> tab", use the tab I lent you: find it with `tabs` (`lent: true`) and pass its id as `tab`. Don't open a new tab or navigate it away. If it isn't listed, ask me to lend it. When done, release it with `tabs` close.
    '';
  };
}
