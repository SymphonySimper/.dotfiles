{
  config,
  lib,
  mkGetTheme,
  ...
}:
{
  config = lib.mkIf config.programs.kitty.enable {
    desktop.keybinds = [
      {
        mods = [ "super" ];
        key = "t";
        command = lib.getExe config.programs.kitty.package;
      }
    ];

    xdg.terminal-exec = {
      enable = true;
      settings.default = [ "kitty.desktop" ];
    };

    programs.tmux.terminal = "kitty";

    # Appended to the auto themes, as they override the colors in kitty.conf
    xdg.configFile =
      let
        mkColors = color: {
          text = lib.mkAfter ''
            tab_bar_background ${color.crust.hex}
            inactive_tab_background ${color.surface0.hex}
            color105 ${color.lavender.hex}
          '';
        };
      in
      lib.mapAttrs' (name: lib.nameValuePair "kitty/${name}-theme.auto.conf") rec {
        light = mkColors config.theme.colors.light;
        dark = mkColors config.theme.colors.dark;
        no-preference = light;
      };

    programs.kitty = {
      autoThemeFiles =
        let
          mkTheme =
            flavor:
            mkGetTheme {
              name = "%NAME%-%FLAVOR%";
              inherit flavor;
            };
        in
        rec {
          light = mkTheme config.theme.flavors.light;
          dark = mkTheme config.theme.flavors.dark;
          noPreference = light;
        };

      shellIntegration.mode = "no-prompt-mark no-cursor";

      font = {
        size = 12;
        name = config.theme.fonts.mono.name;
      };

      settings = {
        shell = config.home.shell.interactive;
        allow_remote_control = false;
        hide_window_decorations = true;
        scrollback_lines = 5000;
        mouse_hide_wait = -1;
        enabled_layouts = "splits,stack";

        dim_opacity = 0.9;
        disable_ligatures = "always";

        cursor_shape = "block";
        cursor_shape_unfocused = "hollow";
        cursor_blink_interval = 0;

        tab_bar_edge = "top";
        tab_bar_style = "separator";
        tab_separator = "''";
        tab_title_template = "' [{index}] {title} '";

        # performance
        auto_reload_config = -1;
        wayland_enable_ime = false;

        clear_all_shortcuts = true;
      };

      keybindings =
        let
          launchCurr = "launch --cwd=current";
          launchCurrTab = "${launchCurr} --type=tab";
        in
        {
          "ctrl+shift+c" = "copy_to_clipboard";
          "ctrl+shift+v" = "paste_from_clipboard";

          "ctrl+shift+equal" = "change_font_size all +2.0";
          "ctrl+shift+plus" = "change_font_size all +2.0";

          "alt+v" = "${launchCurrTab} --stdin-source=@screen_scrollback $EDITOR";
          "alt+shift+v" = "open_url_with_hints";

          "alt+t" = "${launchCurrTab}";
          "alt+shift+c" = "close_tab";
          "alt+1" = "goto_tab 1";
          "alt+2" = "goto_tab 2";
          "alt+3" = "goto_tab 3";
          "alt+4" = "goto_tab 4";
          "alt+5" = "goto_tab 5";
          "alt+6" = "goto_tab 6";
          "alt+7" = "goto_tab 7";
          "alt+8" = "goto_tab 8";
          "alt+9" = "goto_tab 9";

          "alt+=" = "${launchCurr} --location=vsplit";
          "alt++" = "${launchCurr} --location=hsplit";
          "alt+shift+w" = "close_window";
          "alt+m" = "toggle_layout stack"; # workaround for pane zoom
          ## focus
          "alt+h" = "neighboring_window left";
          "alt+j" = "neighboring_window down";
          "alt+k" = "neighboring_window up";
          "alt+l" = "neighboring_window right";
          ## resize
          "alt+shift+h" = "resize_window wider";
          "alt+shift+j" = "resize_window shorter";
          "alt+shift+k" = "resize_window taller";
          "alt+shift+l" = "resize_window narrower";
          "alt+shift+r" = "resize_window reset";
          ## move
          "alt+ctrl+h" = "move_window left";
          "alt+ctrl+j" = "move_window down";
          "alt+ctrl+k" = "move_window up";
          "alt+ctrl+l" = "move_window right";
        };
    };
  };
}
