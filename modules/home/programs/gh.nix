{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.gh;
  gh = lib.getExe cfg.package;
  git = lib.getExe config.programs.git.package;

  # "Mine" means the gh user is a repo admin, so org repos count too.
  prMerge = pkgs.writeShellScript "pr-merge" ''
    die() {
      echo "pr-merge: $1" >&2
      exit 1
    }

    number=$1
    if [[ ! $number =~ ^[0-9]+$ ]]; then
      die "usage: pr-merge <pr-number> (run inside the repo)"
    fi

    query='
      query($owner: String!, $repo: String!, $number: Int!) {
        repository(owner: $owner, name: $repo) {
          viewerPermission
          rebaseMergeAllowed
          pullRequest(number: $number) { id state mergeable url }
        }
      }'

    fields='
      .data.repository
      | [.viewerPermission, .rebaseMergeAllowed]
        + (.pullRequest | [.id, .state, .mergeable, .url])
      | @tsv'

    mutation='
      mutation($id: ID!) {
        mergePullRequest(input: { pullRequestId: $id, mergeMethod: REBASE }) {
          clientMutationId
        }
      }'

    # {owner} and {repo} are filled in by gh from the current repo's remote.
    if ! IFS=$'\t' read -r permission rebase_allowed id state mergeable url < <(
      ${gh} api graphql \
        -F owner='{owner}' -F repo='{repo}' -F number="$number" \
        -f query="$query" --jq "$fields"
    ); then
      die "could not load PR #$number"
    fi

    if [[ $permission != ADMIN ]]; then
      die "not an admin of $url ($permission); follow the repo's merge conventions or ask"
    elif [[ $rebase_allowed != true ]]; then
      die "rebase-merge is disabled for $url; ask, never use a merge commit"
    elif [[ $state != OPEN ]]; then
      die "$url is $state"
    elif [[ $mergeable == CONFLICTING ]]; then
      die "$url has conflicts; ask, never use a merge commit"
    fi

    if ! ${gh} api graphql -f id="$id" -f query="$mutation" --silent; then
      die "merge failed for $url; ask, never use a merge commit"
    fi

    echo "merged $url"
  '';

  repoCreate = pkgs.writeShellScript "repo-create" ''
    set -e
    root=$(${git} rev-parse --show-toplevel)

    # With only rebase allowed, it is always the default merge method.
    repo=$(${gh} api user/repos --jq .full_name \
      -f name="''${root##*/}" \
      -F private=true \
      -F allow_merge_commit=false \
      -F allow_squash_merge=false \
      -F delete_branch_on_merge=true)

    ${git} remote add origin "git@default:$repo.git"
    ${git} push --set-upstream origin HEAD
  '';
in
{
  config = lib.mkIf cfg.enable {
    programs.gh = {
      settings.git_protocol = "ssh";
    };

    programs.ai.context = ''
      ## Creating GitHub repos
      - Only when I ask, and only for new repos: commit first, then run only `${repoCreate}` from inside the repo. It creates a private repo with my merge settings, adds `origin` and pushes. On failure, relay its message and stop.
      - Make it public only if I explicitly ask.

      ## Merging PRs
      - To merge a PR, run only `${prMerge} <number>` from inside the repo; it does all checks. On failure, relay its message and stop. Never use a merge commit.
    '';
  };
}
