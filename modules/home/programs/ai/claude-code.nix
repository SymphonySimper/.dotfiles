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
  options.programs.claude-code = {
    desktop = {
      enable = lib.mkEnableOption "Claude Desktop";

      package = lib.mkOption {
        type = lib.types.package;
        default = aiPkgs.claude-desktop.unwrapped;
      };
    };
  };

  config = lib.mkIf cfg.enable {
    programs.claude-code = {
      package = aiPkgs.claude-code;

      enableMcpIntegration = true;
      context = config.programs.ai.context;
      skills = config.programs.ai.skills;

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

    home.packages = lib.mkIf cfg.desktop.enable [ cfg.desktop.package ];
  };
}
