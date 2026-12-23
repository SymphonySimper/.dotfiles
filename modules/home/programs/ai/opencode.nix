{
  config,
  lib,
  aiPkgs,
  ...
}:
let
  cfg = config.programs.opencode;
  instanceId = "opencode";
in
{
  config = {
    programs.opencode = {
      package = aiPkgs.opencode2;

      enableMcpIntegration = true;
      context = config.programs.ai.context;
      skills = config.programs.ai.skills;

      mutableSettings = true;
    };

    programs.t3code.userSettings = {
      textGenerationModelSelection = lib.mkIf cfg.enable {
        inherit instanceId;
        model = "opencode/big-pickle";
      };

      providerInstances.${instanceId} = {
        driver = "opencode";
        displayName = "OpenCode";
        enabled = cfg.enable;
        config.binaryPath = lib.getExe cfg.package;
      };
    };
  };
}
