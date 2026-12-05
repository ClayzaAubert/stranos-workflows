#!/usr/bin/env bash
set -euo pipefail
# shellcheck source=.stranos/scripts/lib.sh
source .stranos/scripts/lib.sh

rm -rf out && mkdir -p out
test -f app || { echo "missing go binary app" >&2; exit 1; }
cp app out/app && chmod 0755 out/app
write_manifest binary '["./app"]' 'null'
