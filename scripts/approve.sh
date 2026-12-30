#!/usr/bin/env bash
set -euo pipefail
unset AI_AGENT CLAUDECODE

pr=$1
proof=${2:-}
[[ $proof == /* ]] || proof=$PWD/$proof
cd "${3:-.}"

refuse() {
  echo "PR $pr wasn't approved: $1"
  exit 1
}

commit=$(git rev-parse HEAD)
latest=$(gh pr view "$pr" --json headRefOid --jq .headRefOid)

[ "$commit" = "$latest" ] || refuse "this folder isn't on its latest commit. If you tested the PR in another folder, add that folder to the command. If the PR has a new commit, check it out and test what changed first."
[ -z "$(git status --porcelain)" ] || refuse "this folder has changes that aren't in the PR."
grep -qs '```' "$proof" || refuse "it needs proof. Pass a file with the commands you ran and what they printed, in code blocks."

visible=$(LC_ALL=C sed '/<details/,/<\/details>/d' "$proof" | wc -w | tr -d ' ')
[ "$visible" -lt 150 ] || refuse "the visible part of your proof is $visible words. Keep it under 150 and put the output inside <details>."

proof_url=$(gh pr comment "$pr" --body-file "$proof")
gh api "repos/{owner}/{repo}/statuses/$commit" --silent \
  -f state=success -f context=parrot/review -f description="Approved with proof" -f target_url="$proof_url"
echo "Approved PR $pr at ${commit:0:7}."
