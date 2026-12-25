{
  config,
  lib,
  mkGetTheme,
  ...
}:
let
  theme = mkGetTheme {
    name = "%name%-%flavor%";
    flavor = config.theme.flavors.dark;
  };
  shared = import ../_shared.nix { inherit config; };
in
{
  imports = [ ./cd-bookmarks.nix ];

  catppuccin.fish.enable = false;

  programs.fish = {
    enable = lib.mkDefault true;
    generateCompletions = true;

    interactiveShellInit = ''
      set --global fish_greeting ""
      fish_config theme choose ${theme}

      # prompt variables
      set --global _my_prompt_reset (set_color --reset)
      set --global _my_prompt_bold_color (set_color --bold '${shared.prompt.color.hex}')
    '';

    functions = {
      # based on `astronaut` prompt
      fish_prompt.body = ''
        echo -e "$_my_prompt_bold_color$(string replace "$HOME" '~' "$PWD") \n${shared.prompt.arrow}$_my_prompt_reset "
      '';
    };
  };

  programs.nixvim = lib.mkIf config.programs.fish.enable {
    lsp.servers.fish_lsp.enable = true;
    plugins.conform-nvim.formatters.fish = [ "fish_indent" ];
    plugins.treesitter.grammars = [ "fish" ];
  };
}
