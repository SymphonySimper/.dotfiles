{
  config,
  pkgs,
  lib,
  self,
  ...
}:
let
  package = self.packages.${pkgs.stdenv.hostPlatform.system}.bloodlang;

  # Not in nvim-treesitter
  grammar = pkgs.tree-sitter.buildGrammar {
    language = "blood";
    version = "0-unstable-2026-12-22";
    src = pkgs.fetchFromGitHub {
      owner = "anomalyco";
      repo = "tree-sitter-blood";
      rev = "53868306130cb4039580b2d12bf9d57684f93ab8";
      hash = "sha256-5QUow1++wPsIuoDDuCIO/WQfLENPzgGqlgAFRE8BxIc=";
    };
  };
in
{
  options.dev.blood = {
    enable = lib.mkEnableOption "Blood";
  };

  config = lib.mkIf config.dev.blood.enable {
    home.packages = [ package ];

    programs.ai = {
      # The release only bundles SKILL.md, without the references and examples it links to
      skills.blood = "${package.source}/skills/blood";

      context = ''
        ## Blood
        - Blood (`blood`) is installed through Nix: never run `blood update`, `blood toolchain install` or its install script, even if its skill says to.
      '';
    };

    programs.nixvim = {
      filetype.extension.blood = "blood";
      files."ftplugin/blood.lua".localOpts.commentstring = "// %s";

      lsp.servers.blood = {
        enable = true;
        inherit package;
        config = {
          cmd = [
            "blood"
            "lsp"
          ];
          filetypes = [ "blood" ];
          root_markers = [
            "workspace.blood"
            "package.blood"
            ".git"
          ];
        };
      };

      plugins.treesitter.grammarPackages = [ grammar ];
    };
  };
}
