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

      ## Posting on my behalf
      - Before posting, commenting or editing anything public for me (GitHub issues, PRs, comments, messages), show me the exact text and wait for my approval. Keep it short and plain, no fluff.
      - End the body with an AI disclosure, inside the body itself, never as a separate comment:
        `---` then `_AI disclosure: this was researched and written with <agent> (<model>) and reviewed by me before posting._`
    '';
  };
}
