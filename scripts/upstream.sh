#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
read -r pinned sha < upstream.version
case ${1:-} in
  --latest) tag=$(gh api repos/yetone/magpie/releases/latest --jq .tag_name) ;;
  '') tag=$pinned ;;
  *) tag=$1 ;;
esac
[[ $tag =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo 'expected vX.Y.Z' >&2; exit 2; }
if [[ $tag != "$pinned" || ${1:-} == --latest ]]; then
  resolved=$(gh api "repos/yetone/magpie/commits/$tag" --jq .sha)
  if [[ $tag == "$pinned" && $resolved != "$sha" ]]; then echo 'upstream tag moved' >&2; exit 1; fi
  sha=$resolved
fi
[[ $sha =~ ^[0-9a-f]{40}$ ]] || exit 1
printf '%s %s\n' "$tag" "$sha"
