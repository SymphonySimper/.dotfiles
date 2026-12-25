{
  config,
  pkgs,
  lib,
  mkGetTheme,
  ...
}:
{
  options.dev.markdown = {
    enable = lib.mkEnableOption "Markdown";
  };

  config = lib.mkIf config.dev.markdown.enable {
    programs.nixvim = {
      extraPackages = [
        pkgs.prettier
      ];

      lsp.servers.mpls = {
        enable = true;
        config.cmd.__raw =
          let
            themes = builtins.mapAttrs (
              _: flavor:
              mkGetTheme {
                inherit flavor;
                name = "%name%-%flavor%";
              }
            ) config.theme.flavors;
          in
          ''
            function(dispatchers)
              return vim.lsp.rpc.start({
                "mpls",
                "--enable-emoji",
                "--enable-footnotes",
                "--no-auto",
                "--theme",
                vim.o.background == "dark" and "${themes.dark}" or "${themes.light}",
              }, dispatchers)
            end
          '';
      };

      plugins.conform-nvim.formatters = rec {
        markdown = [ "prettier" ];
        "markdown.mdx" = markdown;
      };

      plugins.treesitter.grammars = [
        "markdown"
        "markdown_inline"
      ];
    };
  };
}
