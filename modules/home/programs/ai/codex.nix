{
  config,
  lib,
  aiPkgs,
  ...
}:
let
  cfg = config.programs.codex;
in
{
  config = lib.mkIf cfg.enable {
    programs.codex = {
      package = aiPkgs.codex;

      enableMcpIntegration = true;
      context = config.programs.ai.context;

      mutableSettings = true;
    };
  };
}
