#!/usr/bin/env bash
# Shared helpers for the Stranos reusable workflow. These scripts run inside the
# user repository checkout on a GitHub Actions runner.
set -euo pipefail

: "${FRAMEWORK:?FRAMEWORK is required}"
: "${NODE_VERSION:=22}"
: "${BUN_VERSION:=1.4.5}"
: "${PACKAGE_MANAGER:=npm}"
: "${TARGET_ARCH:=amd64}"
: "${GITHUB_SHA:=unknown}"
: "${GITHUB_REF:=unknown}"

run_install() {
  if [ -n "${INSTALL_COMMAND:-}" ]; then
    eval "$INSTALL_COMMAND"
    return
  fi
  case "$PACKAGE_MANAGER" in
    pnpm) if [ -f pnpm-lock.yaml ]; then pnpm install --frozen-lockfile; else pnpm install; fi ;;
    yarn) if [ -f yarn.lock ]; then yarn install --frozen-lockfile; else yarn install; fi ;;
    bun) if [ -f bun.lockb ]; then bun install --frozen-lockfile; else bun install; fi ;;
    *) if [ -f package-lock.json ]; then npm ci; else npm install; fi ;;
  esac
}

run_build() {
  if [ -n "${BUILD_COMMAND:-}" ]; then
    eval "$BUILD_COMMAND"
    return
  fi
  case "$PACKAGE_MANAGER" in
    pnpm) pnpm run build ;;
    yarn) yarn run build ;;
    bun) bun run build ;;
    *) npm run build ;;
  esac
}

# write_manifest <kind> <cmd-json> <static-json>
write_manifest() {
  local kind="$1" cmd="$2" static="$3" node="null" bun="null"
  case "$kind" in
    node) node="\"$NODE_VERSION\"" ;;
    bun) bun="\"$BUN_VERSION\"" ;;
  esac
  jq -n \
    --arg fw "$FRAMEWORK" \
    --arg kind "$kind" \
    --argjson node "$node" \
    --argjson bun "$bun" \
    --argjson cmd "$cmd" \
    --argjson static "$static" \
    --arg sha "$GITHUB_SHA" \
    --arg ref "$GITHUB_REF" \
    --arg arch "$TARGET_ARCH" \
    --arg at "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
    '{schema:1,framework:$fw,
      runtime:{kind:$kind,node:$node,bun:$bun,cmd:$cmd},
      static:$static,
      health:{path:"/",timeout_s:30},
      build:{sha:$sha,ref:$ref,built_at:$at,arch:$arch}}' > out/manifest.json
}
