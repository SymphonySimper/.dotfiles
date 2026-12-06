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
  config = {
    programs.antigravity-cli = {
      package = aiPkgs.antigravity-cli;

      enableMcpIntegration = true;
      context.GEMINI = config.programs.ai.context;

      mutableSettings = true;
    };

    programs.t3code.userSettings = {
      providerInstances.antigravity = {
        driver = "antigravity";
        displayName = "Antigravity";
        enabled = cfg.enable;
        config.binaryPath = lib.getExe cfg.package;
      };
    };
  };
}
