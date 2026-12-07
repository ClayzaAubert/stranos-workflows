#!/usr/bin/env bash
set -euo pipefail
# shellcheck source=.stranos/scripts/lib.sh
source .stranos/scripts/lib.sh

run_install
if [ -n "${BUILD_COMMAND:-}" ]; then
  run_build
elif node -e 'const fs=require("fs");const s=JSON.parse(fs.readFileSync("package.json","utf8")).scripts;process.exit(s&&s.build?0:1)'; then
  run_build
else
  echo "no build script; packaging the repository as-is"
fi
