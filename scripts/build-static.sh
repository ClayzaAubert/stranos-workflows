#!/usr/bin/env bash
set -euo pipefail
# shellcheck source=.stranos/scripts/lib.sh
source .stranos/scripts/lib.sh

# A repository that only contains pre-built files needs no install/build.
if [ -f package.json ]; then
  run_install
  run_build
else
  echo "no package.json; treating the repository as prebuilt static output"
fi
