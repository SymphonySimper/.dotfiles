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
      - Use the `browse` MCP server only when a task needs my logins or open tabs, when a site won't load any other way, or when I ask. It drives my day-to-day browser.
      - For anything we're building, use your built-in or preview browser (e.g. `preview_*` in T3 Code). If you don't have one, use headless Chromium through Nix, not `browse`.
      - To read a public page, use web fetch or search. If it needs JavaScript or clicking but no login, use the same browser as for local development.
      - Before an action that's hard to undo (publish, submit, pay, delete, send), tell me what you're about to do and wait, unless I asked for that exact action.
      - Enter text with `locator.fill(text)`, never `type`, `insertText` or `pressSequentially`. `\n` adds a line break without sending.
      - When I say "takeover" or "use my <site> tab", use the tab I lent you: find it with `tabs` (`lent: true`) and pass its id as `tab`. Don't open a new tab or navigate it away. If it isn't listed, ask me to lend it. When done, release it with `tabs` close.
    '';
  };
}
