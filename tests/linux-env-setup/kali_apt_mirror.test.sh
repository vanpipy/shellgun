#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../../bin/linux-env-setup" || true

apt_dir=$(mktemp -d)
trap 'rm -rf -- "$apt_dir"' EXIT
mkdir -p "$apt_dir/sources.list.d"
sudo() { "$@"; }

existing="$apt_dir/sources.list.d/kali.sources"
managed="$apt_dir/sources.list.d/shellgun-kali.list"
printf 'Types: deb\nSuites:\n kali-rolling\n' > "$existing"
if (kali_apt_mirror "$apt_dir"); then
  echo 'Expected existing deb822 source to block mirror creation' >&2
  exit 1
fi
[[ ! -e "$managed" ]]
[[ "$(< "$existing")" == $'Types: deb\nSuites:\n kali-rolling' ]]
rm "$existing"
kali_apt_mirror "$apt_dir"
kali_apt_mirror "$apt_dir"
[[ "$(< "$managed")" == 'deb https://mirrors.tuna.tsinghua.edu.cn/kali kali-rolling main non-free contrib non-free-firmware' ]]
printf 'custom content\n' > "$managed"
if (kali_apt_mirror "$apt_dir"); then exit 1; fi
[[ "$(< "$managed")" == 'custom content' ]]
echo 'Kali mirror preservation checks passed'
