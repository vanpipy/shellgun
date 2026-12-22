#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../../bin/android-dev-setup"

SDK_ROOT=$(mktemp -d)
trap 'rm -rf -- "$SDK_ROOT"' EXIT
ANDROID_VERSION=android-36
BUILD_TOOLS=36.0.0
NDK_VERSION=27.1.12297006
status=0
failed_package=
sdkmanager() {
  case "$1" in
    --licenses)
      local reply
      read -r reply
      printf '%s\n' "$reply" > "$SDK_ROOT/reply"
      return "$status" ;;
    --list_installed)
      echo query >> "$SDK_ROOT/trace"
      printf '  Path | Version | Description | Location\n'
      printf '  platforms;android-360 | 1 | Other platform | platforms/android-360\n'
      printf '  build-tools;36.0.0 | 36.0.0 | Build tools | build-tools/36.0.0\n'
      return "$status" ;;
    *)
      printf '%s\n' "$1" >> "$SDK_ROOT/trace"
      [[ "$1" != "$failed_package" ]] ;;
  esac
}

accept_licenses <<< n
[[ "$(< "$SDK_ROOT/reply")" == n ]]
ACCEPT_LICENSES=true
accept_licenses
[[ "$(< "$SDK_ROOT/reply")" == y ]]
status=19
rc=0
accept_licenses || rc=$?
[[ "$rc" == 19 ]]
if install_sdk_components; then exit 1; fi
[[ "$(< "$SDK_ROOT/trace")" == query ]]

status=0
: > "$SDK_ROOT/trace"
install_sdk_components
[[ "$(< "$SDK_ROOT/trace")" == $'query\nplatforms;android-36\nplatform-tools\nndk;27.1.12297006' ]]
: > "$SDK_ROOT/trace"
failed_package=platform-tools
if install_sdk_components; then exit 1; fi
[[ "$(< "$SDK_ROOT/trace")" == $'query\nplatforms;android-36\nplatform-tools\nndk;27.1.12297006' ]]
echo 'Android package and license checks passed'
