{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.programs.epic-games-launcher = {
    enable = lib.mkEnableOption "Epic Games Launcher";
  };

  config = lib.mkIf config.programs.epic-games-launcher.enable {
    nixpkgs.config.allowUnfreePackages = [ "epic-games-launcher" ];

    environment.systemPackages = [ pkgs.epic-games-launcher ];
  };
}
