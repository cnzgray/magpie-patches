#!/bin/bash
set -euo pipefail
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
exec 9>/var/run/magpie-candidate.lock
flock -n 9 || exit 0
trap 'logger -t magpie-candidate "Pull or verification failed at line $LINENO"' ERR
image=ghcr.io/cnzgray/magpie-patches:candidate
# Resolve the registry image ID before pulling. A concurrent tag update fails closed.
expected=$(docker manifest inspect "$image" | jq -er '.config.digest | select(test("^sha256:[0-9a-f]{64}$"))')
docker pull "$image" >/dev/null
actual=$(docker image inspect --format '{{.Id}}' "$image")
[[ $actual == "$expected" ]]
logger -t magpie-candidate "Verified $image $actual; no deployment"
