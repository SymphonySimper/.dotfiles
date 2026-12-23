{
  config,
  lib,
  pkgs,
  self,
  ...
}:
let
  cfg = config.programs.ai.mcp;

  package = self.packages.${pkgs.stdenv.hostPlatform.system}.baku;
in
{
  options.programs.ai.mcp.baku = {
    enable = lib.mkEnableOption "Baku";
  };

  config = lib.mkIf (cfg.enable && cfg.baku.enable) {
    home.packages = [ package ];

    programs.mcp.servers.baku = {
      command = lib.getExe package;
      args = [ "mcp" ];
    };

    programs.ai.skills.baku = "${package}/skills/baku";

    programs.ai.context = ''
      ## Baku
      - Baku (`ba`) is installed through Nix: never run `ba update`, even if its skill says to.
    '';
  };
}
