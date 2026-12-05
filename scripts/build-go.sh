#!/usr/bin/env bash
set -euo pipefail
# shellcheck source=.stranos/scripts/lib.sh
source .stranos/scripts/lib.sh

CGO_ENABLED=0 go build -trimpath -ldflags "-s -w" -o app .
