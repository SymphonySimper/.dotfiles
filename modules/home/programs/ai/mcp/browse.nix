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
  };
}
