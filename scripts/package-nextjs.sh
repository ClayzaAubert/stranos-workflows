#!/usr/bin/env bash
set -euo pipefail
# shellcheck source=.stranos/scripts/lib.sh
source .stranos/scripts/lib.sh

rm -rf out && mkdir -p out
test -d .next/standalone || { echo "missing .next/standalone (set output: 'standalone')" >&2; exit 1; }
cp -a .next/standalone/. out/
mkdir -p out/.next
cp -a .next/static out/.next/static
if [ -d public ]; then cp -a public out/public; fi
write_manifest node '["node","server.js"]' 'null'
