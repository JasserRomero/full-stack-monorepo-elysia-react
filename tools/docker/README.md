# tools/docker

Container infrastructure for the template.

## Starting PostgreSQL 18

```bash
cp tools/docker/.env.example tools/docker/.env   # edit credentials
docker compose -f tools/docker/docker-compose.yml up -d
```

- `.sql`/`.sh` scripts in `postgres/init/` run once, on the volume's first initialization.
- PostgreSQL 18 gotcha: the official image's data directory is now `/var/lib/postgresql` (previously `/var/lib/postgresql/data`). The named volume already points there.

### Production tuning

The image defaults are reasonable for development. Before changing anything in production:

- `shared_buffers` (default 128MB): on a dedicated DB host, ~25% of RAM. Passed as `command: ["-c", "shared_buffers=2GB"]` on the service.
- `max_connections` (default 100): raising it costs RAM per connection; the right answer is almost always a pooler (pgbouncer) in front, not more connections.

## App images

The `Dockerfile`s live in each app and are built **from the repo root** (they need the workspace context):

```bash
docker build -f apps/api/Dockerfile -t api .
docker build -f apps/web/Dockerfile -t web .
```

Both are multi-stage with `oven/bun` as the build base: install with `--frozen-lockfile`, build, and the final image carries only the artifact (the API is bundled into a single `dist/index.js` on `oven/bun`; the web is static `dist/` on `nginx:alpine` with SPA fallback).

Production `/api` routing (the web client targets same-origin `/api` by default): route `/api/*` to the API container at your reverse proxy/ingress — same contract as the Vite dev proxy, no CORS needed. Alternatively, build the web with `VITE_API_URL` pointing at a public API origin (then the API must enable CORS).

## moon ↔ Docker integration

moon can optimize Docker builds in large monorepos:

```bash
moon docker scaffold api   # generates a workspace skeleton in .moon/docker/
                           # (manifests only) + the project's sources and its dependencies
moon docker setup          # installs the toolchain inside the container
moon docker prune          # prunes node_modules down to production-only needs
```

The pattern: copy `.moon/docker/workspace` first (manifests → cached `bun install` layer), then `.moon/docker/sources` (code). The current Dockerfiles don't need it — the workspace is small and they copy manifests by hand — but as the monorepo grows, migrating to `moon docker scaffold` pays off.

Important: `.dockerignore` (at the root) must include `.moon/cache` — moon's local cache never enters the build context. `.moon/docker` is generated and is git-ignored too.
