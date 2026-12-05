#!/usr/bin/env bash
set -euo pipefail
# shellcheck source=.stranos/scripts/lib.sh
source .stranos/scripts/lib.sh

export NITRO_PRESET="${NITRO_PRESET:-node-server}"
run_install
run_build
