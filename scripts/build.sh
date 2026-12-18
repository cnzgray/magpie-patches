#!/usr/bin/env bash
set -euo pipefail
src=$1; version=$2; host=${3:-}
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+-p[0-9a-f]{12}$ ]] || exit 2
image=magpie-local:$version
engine=()
if [[ -n $host ]]; then
  [[ $host =~ ^[a-zA-Z0-9_][a-zA-Z0-9_.@-]*$ ]] || exit 2
  engine=(ssh -o BatchMode=yes "$host")
fi
run() { if [[ -n $host ]]; then "${engine[@]}" docker "$@"; else docker "$@"; fi; }
if ! run image inspect "$image" >/dev/null 2>&1; then
  COPYFILE_DISABLE=1 tar -czf - -C "$src" . | run build --build-arg "VERSION=$version" -t "$image" - >&2
fi
id=$(run image inspect --format '{{.Id}}' "$image")
[[ $id =~ ^sha256:[0-9a-f]{64}$ ]]
reported=$(run run --network none --rm "$id" --version)
[[ $reported == "magpie $version" || $reported == "magpie v$version" ]] || { echo "unexpected version: $reported" >&2; exit 1; }
printf '%s %s\n' "$image" "$id"
