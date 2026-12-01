{ lib, ... }: {
  options.programs.ai.context = lib.mkOption {
    type = lib.types.lines;
    description = "Global context for agents";
    default = "";
  };

  config = {
    programs.ai.context = lib.mkOrder 0 ''
      # Personal preferences

      ## Missing tools
      - If a command isn't on PATH (e.g. ffmpeg), run it through Nix instead of installing it or giving up: `nix run nixpkgs#ffmpeg -- <args>`. For several tools at once, use `nix shell nixpkgs#ffmpeg nixpkgs#imagemagick -c <cmd>`.
    '';
  };
}
