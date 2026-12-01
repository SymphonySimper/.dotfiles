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

      ## Merging PRs
      - When I say "merge" a PR, run `pr-merge <PR>` and nothing else. It checks that I own the repo, that rebase-merge is allowed and that there are no conflicts, then runs `gh pr merge --rebase`. Don't redo those checks yourself.
      - If it exits non-zero, show me its message and stop. Never fall back to a merge commit.
      - For repos I don't own (exit 3), follow the repo's conventions or ask.
    '';
  };
}
