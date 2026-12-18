#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
cd "$1"
suite=internal/provider/codex_skip_base_test.go
[[ ! -e $suite ]] || { echo "test name collision: $suite" >&2; exit 1; }
cp "$root/tests/codex_skip_base_test.go" "$suite"
binary=$(mktemp)
trap 'rm -f "$suite" "$binary"' EXIT
go test -c -o "$binary" ./internal/provider
(
  cd internal/provider
  unset MAGPIE_CODEX_INJECT_BASE_INSTRUCTIONS
  "$binary" -test.run '^Test(Codex(Body|InstructionsSaved|PromptsSameMtime|SignAndBody)|PrivateCodexBase$)'
  for inject in false true; do
    MAGPIE_CODEX_INJECT_BASE_INSTRUCTIONS=$inject "$binary" -test.run '^TestPrivateCodexBase$'
  done
)
