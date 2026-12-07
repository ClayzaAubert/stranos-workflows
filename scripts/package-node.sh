#!/usr/bin/env bash
set -euo pipefail
# shellcheck source=.stranos/scripts/lib.sh
source .stranos/scripts/lib.sh

rm -rf out && mkdir -p out
# Ship the source only. Dependencies are installed again for production below,
# so dev dependencies from the build step never reach the server.
tar -C . \
  --exclude=.git --exclude=.github --exclude=.stranos \
  --exclude=node_modules --exclude=out --exclude=artifact.tar.gz --exclude=build.log \
  -cf - . | tar -C out -xf -

pushd out >/dev/null
case "$PACKAGE_MANAGER" in
  pnpm) pnpm install --prod --frozen-lockfile ;;
  yarn) yarn install --production --frozen-lockfile ;;
  bun) bun install --production ;;
  *)
    if [ -f package-lock.json ]; then
      npm ci --omit=dev
    else
      npm install --omit=dev
    fi
    ;;
esac

entry=$(node - <<'JS'
const fs = require('fs')
const pkg = JSON.parse(fs.readFileSync('package.json', 'utf8'))
const exists = f => Boolean(f) && fs.existsSync(f)
const strip = f => f.replace(/^\.\//, '')
function fromStart(script) {
  if (!script) return null
  const parts = script.trim().split(/\s+/)
  let i = 0
  while (i < parts.length && /^[A-Za-z_][A-Za-z0-9_]*=/.test(parts[i])) i++
  if (parts[i] === 'node' || parts[i] === 'nodejs' || parts[i] === 'bun') i++
  const candidate = parts[i]
  if (candidate && /\.(c|m)?js$/.test(candidate) && exists(candidate)) return strip(candidate)
  return null
}
let entry = fromStart(pkg.scripts && pkg.scripts.start)
if (!entry && exists(pkg.main)) entry = strip(pkg.main)
if (!entry) {
  for (const f of ['server.js', 'index.js', 'app.js', 'main.js', 'dist/index.js', 'dist/server.js', 'src/index.js', 'src/server.js']) {
    if (exists(f)) { entry = f; break }
  }
}
if (!entry) {
  console.error('cannot resolve the Node entry file: set "start": "node <file>" or "main" in package.json')
  process.exit(1)
}
process.stdout.write(entry)
JS
)
popd >/dev/null

start=$(jq -r '.scripts.start // ""' package.json)
runtime=node
if printf '%s' "$start" | grep -Eq '^([A-Za-z_][A-Za-z0-9_]*=[^[:space:]]+[[:space:]]+)*bun([[:space:]]|$)'; then
  runtime=bun
fi
write_manifest "$runtime" "$(jq -nc --arg r "$runtime" --arg e "$entry" '[$r,$e]')" 'null'