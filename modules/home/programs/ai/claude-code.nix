{
  config,
  lib,
  aiPkgs,
  ...
}:
let
  cfg = config.programs.claude-code;
in
{
  config = lib.mkIf cfg.enable {
    programs.claude-code = {
      package = lib.mkDefault aiPkgs.claude-code;

      enableMcpIntegration = true;
      context = config.programs.ai.context;

      mutableSettings = true;

      settings = {
        enableArtifact = false;
        theme = "auto";
      };
    };
  };
}
