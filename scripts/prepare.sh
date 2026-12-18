#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
[[ $1 =~ ^[0-9a-f]{40}$ ]] || exit 2
mkdir "$2"
cd "$2"
curl -fsSL "https://codeload.github.com/yetone/magpie/tar.gz/$1" | tar -xz --strip-components=1
for patch in "$root"/patches/*.patch; do
  git apply --check "$patch"
  git apply "$patch"
done
