{
  config,
  pkgs,
  lib,
  mkGetTheme,
  mkThemeWrapper,
  ...
}:
let
  cfg = config.programs.fzf;

  themes = pkgs.linkFarm "fzf-themes" (
    builtins.mapAttrs (
      _: flavor:
      mkGetTheme {
        inherit flavor;
        package = "fzf";
        name = "%name%-fzf-%flavor%.rc";
      }
    ) config.theme.flavors
  );

  mkIntegration =
    shell:
    pkgs.runCommand "fzf-integration-${shell}" { } ''
      ${lib.getExe' cfg.package "fzf"} --${shell} > $out
    '';
in
{
  catppuccin.fzf.enable = false;

  programs.fzf = {
    enable = lib.mkDefault true;
    package = mkThemeWrapper pkgs.fzf "--run 'export FZF_DEFAULT_OPTS_FILE=${themes}/$theme'";
    defaultOptions = [
      "--reverse"
      "--bind=change:top"
    ];

    enableBashIntegration = false;
    enableFishIntegration = false;
  };

  programs.nixvim.dependencies.fzf.package = cfg.package;

  programs.bash.initExtra = lib.mkIf cfg.enable "source ${mkIntegration "bash"}";
  programs.fish.interactiveShellInit = lib.mkIf cfg.enable "source ${mkIntegration "fish"}";
}
