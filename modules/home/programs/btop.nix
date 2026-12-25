{
  config,
  pkgs,
  lib,
  mkGetTheme,
  mkThemeWrapper,
  ...
}:
let
  cfg = config.programs.btop;

  themes = pkgs.linkFarm "btop-themes" (
    lib.mapAttrs' (
      mode: flavor:
      lib.nameValuePair "${mode}/catppuccin.theme" (mkGetTheme {
        inherit flavor;
        package = "btop";
        name = "%name%_%flavor%.theme";
      })
    ) config.theme.flavors
  );
in
{
  options.programs.btop = {
    gpu = {
      amd = lib.mkEnableOption "AMD";
      nvidia = lib.mkEnableOption "Nvidia";
    };
  };

  config = {
    catppuccin.btop.enable = false;

    programs.btop = {
      enable = lib.mkDefault true;

      package = mkThemeWrapper (pkgs.btop.override {
        # GPU support
        rocmSupport = cfg.gpu.amd; # amd
        cudaSupport = cfg.gpu.nvidia; # nvida
      }) "--add-flags '--themes-dir ${themes}/$theme'";

      settings = {
        color_theme = "catppuccin";
        vim_keys = true;
        shown_boxes = "cpu mem net proc gpu0";
        update_ms = 2000; # recommended
        proc_tree = false;
      };
    };
  };
}
