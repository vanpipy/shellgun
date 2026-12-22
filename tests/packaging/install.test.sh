#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
checkout="$scratch/checkout"
prefix="$scratch/installed here"
mkdir -p "$checkout"
cp -R "$root/bin" "$root/scripts" "$root/Makefile" "$checkout/"

for command in security-configure speckit-configure; do
  bash "$checkout/bin/$command" --help > "$scratch/help"
  grep -q 'Usage' "$scratch/help"
done
make -C "$checkout" install PREFIX="$prefix"
mv "$checkout" "$scratch/moved"
cd "$scratch"
commands=(security-configure speckit-configure android-dev-setup linux-env-setup git-push-current-branch)
for command in "${commands[@]}"; do
  [[ -x "$prefix/bin/$command" ]]
  if [[ "$command" != git-push-current-branch ]]; then
    "$prefix/bin/$command" --help > "$scratch/help"
    grep -qi 'usage' "$scratch/help"
  fi
done
comp_bash="$prefix/share/bash-completion/completions/security-configure"
comp_zsh="$prefix/share/zsh/site-functions/_security-configure"
[[ -f "$comp_bash" && -f "$comp_zsh" ]]
make -C "$scratch/moved" uninstall PREFIX="$prefix"
for command in "${commands[@]}"; do [[ ! -e "$prefix/bin/$command" ]]; done
[[ ! -e "$comp_bash" && ! -e "$comp_zsh" ]]
echo 'Checkout, standalone install, and uninstall checks passed'
