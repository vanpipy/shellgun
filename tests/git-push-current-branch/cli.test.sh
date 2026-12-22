#!/usr/bin/env bash
set -euo pipefail
script=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/bin/git-push-current-branch
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
git init -q --bare "$scratch/remote"
git init -q -b main "$scratch/local"
cd "$scratch/local"
git -c user.name=Test -c user.email=test@example.invalid commit -qm baseline --allow-empty
git remote add origin "$scratch/remote"
git remote add 'with.dot' "$scratch/remote"
bash "$script" --dry-run
bash "$script" -r 'with.dot' -u --dry-run
for flag in -r --remote; do
  if output=$(bash "$script" "$flag" 2>&1); then exit 1; fi
  [[ "$output" == *"$flag requires a remote name"* ]]
done
if output=$(bash "$script" -r 'withXdot' --dry-run 2>&1); then exit 1; fi
[[ "$output" == *'has no push URL'* ]]
git checkout -q --detach
if output=$(bash "$script" --dry-run 2>&1); then exit 1; fi
[[ "$output" == *'no current branch'* ]]
echo 'Git push CLI checks passed'
