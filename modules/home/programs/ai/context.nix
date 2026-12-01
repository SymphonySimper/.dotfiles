{ lib, ... }:
let
  context = ''
    # Personal preferences

    ## Missing tools
    - If a command isn't on PATH (e.g. ffmpeg), run it through Nix instead of installing it or giving up: `nix run nixpkgs#ffmpeg -- <args>`. For several tools at once, use `nix shell nixpkgs#ffmpeg nixpkgs#imagemagick -c <cmd>`.

    ## Merging PRs
    - When I say "merge" a PR in a repo I own, use **rebase and merge** (`gh pr merge <PR> --rebase`), never a regular merge commit. I don't like merge commits.
    - Check ownership first (repo owner vs. `gh api user --jq .login`). If rebase-merge is disabled or the rebase conflicts, stop and ask me. Don't fall back to a merge commit.
    - For repos I don't own, follow the repo's conventions or ask.
  '';
in
{
  options.programs.ai.context = lib.mkOption {
    type = lib.types.lines;
    description = "Global context for agents";
    readOnly = true;
    default = context;
  };
}
