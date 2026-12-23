{ lib, ... }: {
  options.programs.ai.skills = lib.mkOption {
    type = with lib.types; attrsOf (either lines path);
    description = "Global skills for agents, as inline content or a path to a file or directory";
    default = { };
  };
}
