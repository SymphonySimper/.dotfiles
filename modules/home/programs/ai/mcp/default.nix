{ config, lib, ... }: {
  imports = [
    ./browse.nix
  ];

  options.programs.ai.mcp = {
    enable = lib.mkEnableOption "MCP";
  };

  config = {
    programs.mcp.enable = config.programs.ai.mcp.enable;
  };
}
