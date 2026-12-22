#!/usr/bin/env bash
set -euo pipefail

script=${SCRIPT_UT:-"$(dirname "${BASH_SOURCE[0]}")/../../bin/linux-env-setup"}
source "$script" || true

HOME=$(mktemp -d)
export HOME
trap 'command rm -rf -- "$HOME"' EXIT
trace="$HOME/commands"
NVIM_VERSION=0.12.1
REINSTALL_TOOL=""
system_install=no
installed_target=""

record() { printf '%s\n' "$*" >> "$trace"; }
sudo() {
  [[ "$system_install" == yes ]] || return 1
  record "sudo $*"
}
curl() { record "curl $*"; }
tar() { record "tar $*"; }
mv() { record "mv $*"; }
rm() { record "rm $*"; }
ln() { record "ln $*"; }
uname() { echo x86_64; }
nvim_is_installed() { [[ -n "$installed_target" ]] && echo v0.12.1; }
nvim() { :; }
readlink() { printf '%s\n' "$installed_target"; }
vim_config_is_installed() { return 0; }

expect() {
  grep -Fxq -- "$1" "$trace" || { echo "Missing command: $1" >&2; exit 1; }
}
reject() {
  if grep -Eq -- "$1" "$trace"; then
    echo "Unexpected command matching: $1" >&2
    exit 1
  fi
}

for system_install in no yes; do
  if [[ "$system_install" == yes ]]; then
    dir=/usr/local/bin
    target=/opt/nvim/bin/nvim
    prefix="sudo "
  else
    dir="$HOME/.local/bin"
    target="$HOME/.local/nvim/bin/nvim"
    prefix=""
  fi

  : > "$trace"
  setup_neovim
  expect "${prefix}ln -sf $target $dir/nvim"
  expect "${prefix}ln -sfnT $target $dir/neo"
  reject '/vi([[:space:]]|$)'

  : > "$trace"
  installed_target="$target"
  setup_neovim
  expect "${prefix}ln -sfnT $target $dir/neo"
  reject '^curl |/vi([[:space:]]|$)'
  installed_target=""

  : > "$trace"
  uninstall_neovim
  grep -Eq '^.*rm .*\/neo$' "$trace"
  reject '/vi([[:space:]]|$)'
done

echo "Neovim command checks passed"
