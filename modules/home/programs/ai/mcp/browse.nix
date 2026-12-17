{
  config,
  lib,
  aiPkgs,
  ...
}:
let
  cfg = config.programs.ai.mcp;

  # the relay reads settings from its environment, which overrides the extension's options page
  env = {
    OPENCODE_BROWSER_AGENT_WINDOW = "current";
  };
in
{
  options.programs.ai.mcp.browse = {
    enable = lib.mkEnableOption "OpenCode Browse";
  };

  config = lib.mkIf (cfg.enable && cfg.browse.enable && config.programs.chromium.enable) {
    home.packages = [ aiPkgs.opencode-browse ];
    home.sessionVariables = env;

    programs.mcp.servers.browse = {
      command = lib.getExe' aiPkgs.opencode-browse "browse";
      args = [ "mcp" ];
      inherit env;
    };

    programs.chromium.extensions = [
      { id = "mfnicocicmmlkpjnaffgihfjhdgjkdjg"; } # browse
    ];

    programs.ai.context = ''
      ## Browser
      - Use the `browse` MCP server for any site other than what we're developing, especially ones that need my logins. It drives my day-to-day browser, with my logins and tabs. Use a built-in or preview browser only for local development: previews, mock-ups and testing what we're building.
      - To only read a public page, web fetch or search is fine. Use `browse` when you need to log in, click or fill something in.
      - Before an action that's hard to undo (publish, submit, pay, delete, send), tell me what you're about to do and wait, unless I asked for that exact action.
      - Enter text with `locator.fill(text)`, never `type`, `insertText` or `pressSequentially`. `\n` adds a line break without sending.
      - When I say "takeover" or "use my <site> tab", use the tab I lent you: find it with `tabs` (`lent: true`) and pass its id as `tab`. Don't open a new tab or navigate it away. If it isn't listed, ask me to lend it. When done, release it with `tabs` close.
    '';
  };
}
