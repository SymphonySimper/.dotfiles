{
  config,
  lib,
  aiPkgs,
  ...
}:
let
  cfg = config.programs.opencode;
in
{
  config = lib.mkIf cfg.enable {
    programs.opencode = {
      package = lib.mkDefault aiPkgs.opencode2;

      enableMcpIntegration = true;
      context = config.programs.ai.context;

      mutableSettings = true;
    };
  };
}
