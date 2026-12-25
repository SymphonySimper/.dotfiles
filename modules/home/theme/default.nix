{
  inputs,
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.theme;
  themePkgs = inputs.catppuccin.packages.${pkgs.stdenv.hostPlatform.system};

  colorType = lib.types.attrsOf (
    lib.types.submodule {
      options = {
        hex = lib.mkOption { type = lib.types.str; };
        hsl = lib.mkOption { type = lib.types.attrsOf lib.types.str; };
        rgb = lib.mkOption { type = lib.types.attrsOf lib.types.str; };
      };
    }
  );
in
{
  imports = [
    inputs.catppuccin.homeModules.catppuccin

    ./fonts.nix
    ./gtk.nix
  ];

  options.theme = {
    enable = lib.mkEnableOption "Theme" // {
      default = true;
    };

    light = lib.mkEnableOption "Light mode" // {
      default = true;
    };

    flavors = {
      light = lib.mkOption {
        type = lib.types.str;
        description = "Flavor used in light mode";
        default = "latte";
      };
      dark = lib.mkOption {
        type = lib.types.str;
        description = "Flavor used in dark mode";
        default = "mocha";
      };
    };

    accent = lib.mkOption {
      type = lib.types.str;
      description = "Accent color";
      default = "mauve";
    };

    flavor = lib.mkOption {
      readOnly = true;
      type = lib.types.str;
      description = "Active flavor";
      default = cfg.flavors.${if cfg.light then "light" else "dark"};
    };
    altFlavor = lib.mkOption {
      readOnly = true;
      type = lib.types.str;
      description = "Inactive flavor";
      default = cfg.flavors.${if cfg.light then "dark" else "light"};
    };

    colors = lib.mkOption {
      readOnly = true;
      description = "Palettes of the light and dark flavors";
      type = lib.types.attrsOf colorType;
      default =
        let
          palette = builtins.fromJSON (builtins.readFile "${themePkgs.palette}/palette.json");
          mkConvertToString = set: builtins.mapAttrs (_: value: toString value) set;
        in
        builtins.mapAttrs (
          _: flavor:
          builtins.mapAttrs (_: value: {
            hex = value.hex;
            hsl = mkConvertToString value.hsl;
            rgb = mkConvertToString value.rgb;
          }) palette.${flavor}.colors
        ) cfg.flavors;
    };

    color = lib.mkOption {
      readOnly = true;
      description = "Active flavor pallete";
      type = colorType;
      default = cfg.colors.${if cfg.light then "light" else "dark"};
    };
  };

  config = lib.mkIf cfg.enable {
    catppuccin = {
      enable = true;
      autoEnable = true;
      flavor = cfg.flavor;
      accent = cfg.accent;
    };

    _module.args = {
      mkGetTheme =
        {
          name,
          package ? null,
          flavor ? cfg.flavor,
          returnName ? true,
        }:
        let
          formatKeys = {
            name = "%name%";
            flavor = "%flavor%";
            accent = "%accent%";
          };

          mkCapitalize =
            key: value:
            let

              capitalize = if lib.strings.hasInfix key name then false else true;
            in
            if capitalize then
              {
                key = lib.strings.toUpper key;
                value = lib.strings.toSentenceCase value;
              }
            else
              {
                inherit key value;
              };

          format = [
            (mkCapitalize formatKeys.name "catppuccin")
            (mkCapitalize formatKeys.flavor flavor)
            (mkCapitalize formatKeys.accent cfg.accent)
          ];

          formattedName = builtins.replaceStrings (map (f: f.key) format) (map (f: f.value) format) name;
          output = if package != null then "${themePkgs.${package}}/${formattedName}" else formattedName;
        in
        if returnName then output else (builtins.readFile output);
    };
  };
}
