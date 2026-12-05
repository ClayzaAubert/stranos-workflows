#!/usr/bin/env bash
set -euo pipefail
# shellcheck source=.stranos/scripts/lib.sh
source .stranos/scripts/lib.sh

rm -rf out && mkdir -p out
test -d .output || { echo "missing .output" >&2; exit 1; }
cp -a .output/. out/
write_manifest node '["node","server/index.mjs"]' 'null'
