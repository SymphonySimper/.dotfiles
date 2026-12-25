{
  config,
  pkgs,
  lib,
  mkGetTheme,
  ...
}:
let
  cfg = config.programs.yazi;
in
{
  options.programs.yazi = {
    preview = lib.mkEnableOption "Preview" // {
      default = config.programs.kitty.enable;
    };
  };

  config = {
    catppuccin.yazi.enable = false;

    programs.yazi = {
      enable = lib.mkDefault true;
      shellWrapperName = "y";
      package = pkgs.yazi.override {
        optionalDeps = builtins.concatLists [
          [
            pkgs._7zz # archive extraction
          ]
          (lib.optionals cfg.preview [
            pkgs.ffmpeg # video thumbnails
            pkgs.imagemagick # font, HEIC, JPEG XL preview
            pkgs.poppler-utils # PDF preview
            pkgs.resvg # SVG preview
          ])
        ];
      };

      theme.flavor = config.theme.flavors;
      flavors = lib.genAttrs (lib.attrValues config.theme.flavors) (
        flavor:
        pkgs.linkFarm flavor {
          "flavor.toml" = mkGetTheme {
            inherit flavor;
            package = "yazi";
            name = "%flavor%/%name%-%flavor%-%accent%.toml";
          };
          "tmtheme.xml" = mkGetTheme {
            inherit flavor;
            package = "bat";
            name = "%NAME% %FLAVOR%.tmTheme";
          };
        }
      );

      settings = {
        mgr.linemode = "mtime";
        preview.max_width = 1920;

        opener.edit = [
          {
            run = "$EDITOR %s";
            block = true;
          }
        ];

        open.prepend_rules = [
          {
            mime = "{audio,video}/*";
            use = [
              "open"
              "reveal"
            ];
          }
        ];
      };
    };
  };
}
