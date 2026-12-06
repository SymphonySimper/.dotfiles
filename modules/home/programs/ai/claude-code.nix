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
  config = {
    programs.claude-code = {
      package = aiPkgs.claude-code;

      enableMcpIntegration = true;
      context = config.programs.ai.context;

      mutableSettings = true;

      settings = {
        enableArtifact = false;
        theme = "auto";
      };
    };

    programs.t3code.userSettings = {
      providerInstances.claudeAgent = {
        driver = "claudeAgent";
        displayName = "Claude";
        enabled = cfg.enable;

        config = {
          autoCompactWindow = "250000";
          binaryPath = lib.getExe cfg.package;
          homePath = "~/.claude";
        };
      };
    };
  };
}
