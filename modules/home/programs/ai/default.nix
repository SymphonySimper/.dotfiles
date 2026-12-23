{ inputs, pkgs, ... }: {
  imports = [
    ./mcp

    ./context.nix
    ./skills.nix

    # interfaces
    ./antigravity-cli.nix
    ./claude-code.nix
    ./codex.nix
    ./opencode.nix
    ./t3code.nix
  ];

  _module.args = {
    aiPkgs = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
  };
}
