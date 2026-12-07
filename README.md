# Stranos workflows

This repository is the source of the reusable build workflow that Stranos
commits into user repositories as `.github/workflows/stranos.yml`.

Publish it as a public repository, then tag releases such as `v1`, `v1.2`,
`v1.2.3`. Stranos verifies the GitHub Actions OIDC claim `job_workflow_ref`
against `WORKFLOW_REPO`, `WORKFLOW_FILE`, and `WORKFLOW_ALLOWED_REFS`, so only
workflow files from this repository at an allowed tag are trusted.

`WORKFLOW_VERSION` in the Stranos configuration selects the tag used by newly
created projects (for example `v1`).

## Layout

- `.github/workflows/build.yml` — reusable workflow (`workflow_call`).
- `scripts/build-<framework>.sh` — install and build one framework.
- `scripts/package-<framework>.sh` — assemble `out/` and write `out/manifest.json`.

The reusable workflow checks this repository out into `.stranos/` using the
`job.workflow_repository`/`job.workflow_sha` context (which identifies the reused
workflow itself), then runs the matching build/package script. The repository must stay public so the checkout works
without a token. Add a new framework by adding `build-<name>.sh` and
`package-<name>.sh`; only `nextjs`, `nuxt`, `static`, `node`, and `go` are
accepted by Stranos today.

Plain Node services (Express, Fastify, Koa, `node:http`, NestJS) use
`scripts/build-node.sh` and `scripts/package-node.sh`. The entry file comes from
`"start": "node <file>"` (or `"start": "bun <file>"`), then `main`, then a
conventional filename (`server.js`, `index.js`, `app.js`, `dist/index.js`,
`src/index.js`). When the start script uses Bun the manifest declares
`runtime.kind = "bun"` and the server runs the entry with the pinned Bun
release. Only production dependencies are shipped; dev dependencies from the
build step never reach the server.
