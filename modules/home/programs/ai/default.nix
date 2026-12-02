{ inputs, pkgs, ... }: {
  imports = [
    ./mcp

    ./context.nix
    ./claude-code.nix
  ];

  _module.args = {
    aiPkgs = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
  };
}
