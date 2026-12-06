{
  config,
  lib,
  aiPkgs,
  ...
}:
let
  cfg = config.programs.t3code;
in
{
  config = lib.mkIf cfg.enable {
    programs.t3code = {
      # Drop the bundled provider CLIs; each provider sets its own binaryPath.
      package = aiPkgs.t3code-desktop.override {
        t3code = aiPkgs.t3code.override { providerPackages = [ ]; };
      };

      userSettings = {
        projectSettingsFolded = true;
      };

      clientSettings = {
        notificationMode = "notifications-and-sound";
        followUpBehavior = "queue";
      };
    };
  };
}
