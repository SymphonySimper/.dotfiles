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
  config = {
    programs.codex = {
      package = aiPkgs.codex;

      enableMcpIntegration = true;
      context = config.programs.ai.context;

      mutableSettings = true;
    };

    programs.t3code.userSettings = {
      providerInstances.codex = {
        driver = "codex";
        displayName = "Codex";
        enabled = cfg.enable;
        config.binaryPath = lib.getExe cfg.package;
      };
    };
  };
}
