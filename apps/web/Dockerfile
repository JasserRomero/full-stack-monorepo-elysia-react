# Multi-stage build for the React frontend.
# Build from the REPO ROOT so the workspace context is available:
#   docker build -f apps/web/Dockerfile -t web .
FROM oven/bun:1.3-alpine AS build
WORKDIR /repo
# Workspace manifests first, for layer-cached installs.
COPY package.json bun.lock bunfig.toml ./
COPY apps/api/package.json apps/api/
COPY apps/web/package.json apps/web/
COPY packages/config/package.json packages/config/
RUN bun install --frozen-lockfile
COPY packages/config packages/config
# api sources are needed because web imports the Eden Treaty type from api/app.
COPY apps/api apps/api
COPY apps/web apps/web
RUN cd apps/web && bun run build

FROM nginx:alpine AS runtime
COPY --from=build /repo/apps/web/dist /usr/share/nginx/html
# SPA fallback for TanStack Router. /api/* must be routed to the API at your
# reverse proxy/ingress (same-origin, no CORS), or build with VITE_API_URL set
# to a public API origin (then enable CORS on the API). See tools/docker/README.md.
RUN printf 'server {\n  listen 80;\n  root /usr/share/nginx/html;\n  location / { try_files $uri $uri/ /index.html; }\n}\n' > /etc/nginx/conf.d/default.conf
EXPOSE 80
