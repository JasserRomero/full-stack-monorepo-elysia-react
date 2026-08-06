# Multi-stage build for the Elysia API.
# Build from the REPO ROOT so the workspace context is available:
#   docker build -f apps/api/Dockerfile -t api .
FROM oven/bun:1.3-alpine AS base
WORKDIR /repo

FROM base AS build
# Workspace manifests first, for layer-cached installs.
COPY package.json bun.lock bunfig.toml ./
COPY apps/api/package.json apps/api/
COPY apps/web/package.json apps/web/
COPY packages/config/package.json packages/config/
RUN bun install --frozen-lockfile
COPY packages/config packages/config
COPY apps/api apps/api
# bun build bundles dependencies into a single file — the runtime stage needs no node_modules.
RUN cd apps/api && bun build src/index.ts --target bun --outdir dist

FROM base AS runtime
ENV NODE_ENV=production
COPY --from=build /repo/apps/api/dist ./dist
USER bun
EXPOSE 3000
CMD ["bun", "run", "dist/index.js"]
