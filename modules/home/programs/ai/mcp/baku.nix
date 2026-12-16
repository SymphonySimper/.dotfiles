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
  skills.baku = "${package}/skills/baku";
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

    programs.antigravity-cli = { inherit skills; };
    programs.claude-code = { inherit skills; };
    programs.codex = { inherit skills; };
    programs.opencode = { inherit skills; };

    programs.ai.context = ''
      ## Baku
      - Baku (`ba`) is installed through Nix: never run `ba update`, even if its skill says to.
    '';
  };
}
