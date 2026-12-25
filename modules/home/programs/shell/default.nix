{
  config,
  pkgs,
  lib,
  ...
}:
let
  shared = import ./_shared.nix;
in
{
  imports = [
    ./fish

    ./interactive.nix
  ];

  home.sessionVariables = {
    LS_COLORS = ""; # Some programs misbehave when this is not set.
  };

  home.sessionPath = [ "${config.xdg.dataHome}/../bin" ];

  programs.bash = {
    enable = true;
    enableCompletion = true;

    shellOptions = [
      "autocd" # cd when directory
    ];

    initExtra = lib.strings.concatLines [
      (
        let
          reset = "\\e[0m";
        in
        ''
          PS1='\[${shared.prompt.color}\]\w\n${shared.prompt.arrow} \[${reset}\]'
        ''
      )
    ];
  };

  programs.readline = {
    enable = true;

    variables = {
      completion-ignore-case = true;
      show-all-if-ambiguous = true;
    };

    bindings = {
      "\\C-l" = "clear-screen";
      "\\e[Z" = "menu-complete"; # Shift+Tab to cycle through complete options
      "\\ee" = "edit-and-execute-command"; # open and edit command in $EDITOR
    };
  };

  programs.nixvim = {
    extraPackages = [ pkgs.shfmt ];
    lsp.servers.bashls.enable = true;
    plugins.conform-nvim.formatters.sh = [ "shfmt" ];
    plugins.treesitter.grammars = [ "bash" ];
  };
}
