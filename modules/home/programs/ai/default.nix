{ inputs, pkgs, ... }: {
  imports = [
    ./mcp

    ./context.nix

    ./antigravity-cli.nix
    ./claude-code.nix
    ./codex.nix
    ./opencode.nix
  ];

  _module.args = {
    aiPkgs = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
  };
}
