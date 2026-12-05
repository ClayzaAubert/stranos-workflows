#!/usr/bin/env bash
set -euo pipefail
# shellcheck source=.stranos/scripts/lib.sh
source .stranos/scripts/lib.sh

SRC="${OUTPUT_DIR:-}"
if [ -z "$SRC" ]; then
  for candidate in dist build out .output/public; do
    if [ -d "$candidate" ]; then
      SRC="$candidate"
      break
    fi
  done
fi
if [ -z "$SRC" ] || [ ! -d "$SRC" ]; then
  echo "static output directory not found" >&2
  exit 1
fi
# "out" is both a common static output and the artifact directory.
if [ "$SRC" = "out" ]; then
  mv out out.__stranos_src
  SRC=out.__stranos_src
fi
rm -rf out
mkdir -p out
cp -a "$SRC"/. out/
if [ "$SRC" = "out.__stranos_src" ]; then rm -rf out.__stranos_src; fi
write_manifest static 'null' '{"dir":".","spa":true}'
