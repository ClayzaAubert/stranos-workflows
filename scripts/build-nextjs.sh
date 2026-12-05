#!/usr/bin/env bash
set -euo pipefail
# shellcheck source=.stranos/scripts/lib.sh
source .stranos/scripts/lib.sh

run_install
run_build
