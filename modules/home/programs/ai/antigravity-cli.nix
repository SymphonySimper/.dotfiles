{
  config,
  lib,
  aiPkgs,
  ...
}:
let
  cfg = config.programs.antigravity-cli;
in
{
  config = lib.mkIf cfg.enable {
    programs.antigravity-cli = {
      package = lib.mkDefault aiPkgs.antigravity-cli;

      enableMcpIntegration = true;
      context.GEMINI = config.programs.ai.context;

      mutableSettings = true;
    };
  };
}
