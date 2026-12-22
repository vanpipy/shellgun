#!/usr/bin/env bash
set -euo pipefail

script=${SCRIPT_UT:-"$(dirname "${BASH_SOURCE[0]}")/../../bin/linux-env-setup"}
source "$script" || true

fixture=$(mktemp -d)
trap 'rm -rf -- "$fixture"' EXIT
export HOME="$fixture/home"
mkdir -p "$HOME" "$fixture/nvim-linux-x86_64/bin"
printf 'keep my config\n' > "$HOME/.vimrc"
NVIM_VERSION=0.12.1
REINSTALL_TOOL=""
fixture_archive="$fixture/release.tgz"
download=good
reject_promotion=false

sudo() { return 1; }
uname() { echo x86_64; }
nvim_is_installed() {
  [[ -x "$HOME/.local/nvim/bin/nvim" ]] && "$HOME/.local/nvim/bin/nvim" --version
}
curl() {
  [[ "$1" == -fsSL && "$2" == -o ]] || return 2
  case "$download" in
    good) cp -- "$fixture_archive" "$3" ;;
    corrupt) printf 'not an archive\n' > "$3" ;;
    fail) return 1 ;;
  esac
}
mv() {
  if [[ "$reject_promotion" == true && "$3" == */.shellgun-nvim.*/new ]]; then
    return 1
  fi
  command mv "$@"
}
release() {
  printf '#!/usr/bin/env bash\nprintf "%%s\\n" %s\n' "$1" > "$fixture/nvim-linux-x86_64/bin/nvim"
  chmod +x "$fixture/nvim-linux-x86_64/bin/nvim"
  tar -czf "$fixture_archive" -C "$fixture" nvim-linux-x86_64
}

release old
setup_neovim
target="$HOME/.local/nvim/bin/nvim"
[[ "$(readlink "$HOME/.local/bin/nvim")" == "$target" ]]
[[ "$(readlink "$HOME/.local/bin/neo")" == "$target" ]]
[[ "$(neo)" == old ]]

rm "$HOME/.local/bin/neo"
download=fail
setup_neovim
[[ "$(neo)" == old ]]

REINSTALL_TOOL=neovim
for download in fail corrupt; do
  if (setup_neovim); then
    echo "Expected reinstall to reject a $download download" >&2
    exit 1
  fi
  [[ "$(nvim)" == old && "$(< "$HOME/.vimrc")" == 'keep my config' ]]
done

download=good
release new
reject_promotion=true
if (setup_neovim); then exit 1; fi
[[ "$(nvim)" == old && "$(< "$HOME/.vimrc")" == 'keep my config' ]]
reject_promotion=false
rm "$HOME/.local/bin/neo"
printf 'unmanaged\n' > "$HOME/.local/bin/neo"
setup_neovim
[[ "$(nvim)" == new && "$(< "$HOME/.vimrc")" == 'keep my config' ]]
[[ "$(< "$HOME/.local/bin/neo")" == unmanaged ]]

echo "Neovim install and preservation checks passed"
