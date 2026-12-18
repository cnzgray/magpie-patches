#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
tag=''; host=''; build=no
while (($#)); do
  case $1 in
    --tag) tag=${2:?expected vX.Y.Z}; shift ;;
    --build) build=yes ;;
    --ssh) host=${2:?expected SSH target}; shift ;;
    *) echo 'usage: ./verify.sh [--tag vX.Y.Z] [--build [--ssh user@host]]' >&2; exit 2 ;;
  esac
  shift
done
[[ -z $host || $build == yes ]] || exit 2
pin=$(scripts/upstream.sh "$tag")
read -r tag sha <<< "$pin"
echo "upstream $pin"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
scripts/prepare.sh "$sha" "$tmp/src"
scripts/test.sh "$tmp/src"
if [[ $build == yes ]]; then
  digest=$({ echo "$pin"; shasum -a 256 patches/*.patch; } | shasum -a 256 | cut -d' ' -f1)
  version=${tag#v}-p${digest:0:12}
  result=$(scripts/build.sh "$tmp/src" "$version" "$host")
  mkdir -p releases
  receipt="releases/$version.txt"
  printf 'upstream %s\nsource_sha256 %s\nimage %s\n' "$pin" "$digest" "$result" > "$tmp/receipt"
  if [[ -e $receipt ]]; then cmp "$tmp/receipt" "$receipt"; else cp "$tmp/receipt" "$receipt"; fi
  echo "$result ($receipt)"
fi
