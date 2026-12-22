#!/usr/bin/env bash
set -euo pipefail

script=${SCRIPT_UT:-"$(dirname "${BASH_SOURCE[0]}")/../../bin/linux-env-setup"}
source "$script" || true

HOME=$(mktemp -d)
export HOME VOLTA_HOME="$HOME/custom-volta"
trap 'rm -rf -- "$HOME"' EXIT
trace="$HOME/commands"
hooks="$VOLTA_HOME/hooks.json"
REINSTALL_TOOL=""
volta_present=no
node_present=no
node_fails=no
mock_registry=https://registry.npmjs.org/

download_and_execute() { echo "bootstrap $1" >> "$trace"; }
volta_is_installed() { [[ "$volta_present" == yes ]]; }
volta() {
  case "$1" in
    --version) echo 2.0.2 ;;
    list) if [[ "$2" == --default && "$3" == node && "$node_present" == yes ]]; then echo 'runtime node@22.15.0 (default)'; fi ;;
    install)
      echo "install $2" >> "$trace"
      [[ -f "$hooks" ]] || return 1
      [[ "$2" != node || "$node_fails" == no ]]
      ;;
    *) return 1 ;;
  esac
}
npm() {
  case "$*" in
    'config get registry') echo "$mock_registry" ;;
    'config set '*) echo "$*" >> "$trace" ;;
    *) return 1 ;;
  esac
}

setup_volta
grep -Fxq 'bootstrap https://get.volta.sh' "$trace"
[[ -f "$hooks" ]] || { echo 'Missing Volta mirror hooks' >&2; exit 1; }
grep -Fq 'https://registry.npmmirror.com/-/binary/node/v{{version}}/{{filename}}' "$hooks"
grep -Fq '"index": {"prefix": "https://registry.npmmirror.com/-/binary/node/"}' "$hooks"
grep -Fq 'https://registry.npmmirror.com/pnpm/-/' "$hooks"
grep -Fxq 'config set registry=https://registry.npmmirror.com/ --location=user' "$trace"

volta_present=yes
mock_registry=https://packages.example.test/
printf '{}\n' > "$hooks"
: > "$trace"
setup_volta
grep -Fxq 'install node' "$trace"
[[ $(<"$hooks") == '{}' ]]
[[ $(grep -Ec '^bootstrap |^config set ' "$trace") == 0 ]]

node_present=yes
: > "$trace"
setup_volta
[[ $(grep -Fxc 'install node' "$trace") == 0 ]]

node_present=no
node_fails=yes
: > "$trace"
if (setup_volta); then
  echo 'Expected Node installation failure to stop the Volta setup' >&2
  exit 1
fi
[[ $(<"$trace") == 'install node' ]]

# Direct mirror access must not cause setup_git to abort under set -e.
git() { [[ "$*" != *http.proxy* ]]; }
PROXY=-
setup_git

echo 'Volta mirror checks passed'
