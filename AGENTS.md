# AGENTS.md

## Overview

AI-provider-agnostic full-stack monorepo template: Elysia API (Bun) + React web (Vite), end-to-end typed with Eden Treaty, orchestrated with moon v2. This is not a final app: folders with `.gitkeep` are placeholders that each real project fills in.

## Setup

```bash
bun install                                        # install the whole workspace
docker compose -f tools/docker/docker-compose.yml up -d   # PostgreSQL 18 (requires .env, see tools/docker/README.md)
moon run :dev                                      # starts api (:3000) and web (:5173)
```

## Tests and verification

```bash
moon check --all        # build + typecheck for every project
moon run :typecheck     # typecheck only
bun run lint            # oxlint
bun run format:check    # oxfmt
```

## Structure

| Folder               | What it is                                                                              |
| -------------------- | --------------------------------------------------------------------------------------- |
| `apps/web`           | React + Vite + TanStack Router/Query + Tailwind frontend (own rules in its `AGENTS.md`) |
| `apps/api`           | Elysia backend on Bun (own rules in its `AGENTS.md`)                                    |
| `packages/config`    | Shared config: TypeScript presets (`typescript/`) and oxlint/oxfmt (`oxc/`)             |
| `packages/contracts` | Placeholder: shared front↔back schemas/types (TypeBox)                                  |
| `packages/ui`        | Placeholder: shared design system (animate-ui components)                               |
| `tools/docker`       | docker-compose (Postgres 18), Dockerfiles and moon↔Docker integration guide             |
| `tools/scripts`      | Repo utility scripts (`link-skills.sh`)                                                 |
| `organized-skills`   | Skills grouped by domain (source of truth)                                              |
| `.agents`            | Static team conventions + flat symlinks to the skills                                   |
| `.moon`              | moon v2 workspace configuration                                                         |

## Conventions

- moon v2 always: `.moon/toolchains.yml` (plural), `layer` field in `moon.yml`. Never v1 syntax.
- Internal packages: `@repo/<name>`, consumed with `workspace:*`, source-first (no build step).
- The API's `App` type lives in `apps/api/src/app.ts` (a module without `.listen()`); the web app imports it type-only via `api/app` for Eden Treaty.
- Format with oxfmt, lint with oxlint (`packages/config/oxc/`). Strict TypeScript (`packages/config/typescript/base.json`).
- New skills go in `organized-skills/<domain>/<skill>/SKILL.md`; then run `tools/scripts/link-skills.sh`. `.agents/skills/` is the committed generated symlink layer; provider adapters (`.claude/`, `.cursorrules`, `.github/copilot-instructions.md`) are local and gitignored, generated with `tools/scripts/link-skills.sh <provider>`. Never edit any generated layer by hand.

## Dependency policy (minimumReleaseAge)

`bunfig.toml` blocks installing versions published less than 3 days ago (supply-chain protection). If `bun install`/`bun add` fails because of this: **do not lower the value or disable it**. Wait until the version meets the minimum age, or ask for human confirmation to add the package to `minimumReleaseAgeExcludes` (the team's conscious exclusion list).

## Boundaries

**Always do**

- Run `moon run :typecheck` before considering a code change done.
- Use `git mv` to move files while preserving history.
- Keep `apps/web` and `apps/api` compiling; the Eden Treaty flow (`web` → `api/app`) must not break.

**Ask first**

- Adding new dependencies or modifying `minimumReleaseAgeExcludes`.
- Changing the top-level folder structure or the globs in `.moon/workspace.yml` + `workspaces` (they move in lockstep).
- Touching the production Docker/Postgres configuration.

**Never do**

- Generate moon v1 configuration (singular `toolchain.yml`, `type` field).
- Hardcode secrets or credentials (Postgres is configured via `.env`).
- Edit `apps/web/src/routeTree.gen.ts` by hand (TanStack Router generates it).
- Turn the placeholders (`.gitkeep`) into domain code inside the template.
