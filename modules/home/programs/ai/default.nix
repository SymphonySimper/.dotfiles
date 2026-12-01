{ inputs, pkgs, ... }: {
  imports = [
    ./mcp
  ];

  _module.args = {
    aiPkgs = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
  };
}
