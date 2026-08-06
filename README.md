# full-stack-monorepo-elysia-react

> Documentación en español: [README_ES.md](./README_ES.md)

**AI-provider-agnostic** full-stack monorepo template: the infrastructure comes solved, the domain code stays out (placeholders with `.gitkeep`). Works the same with Claude Code, Cursor, Codex or Copilot via [`AGENTS.md`](AGENTS.md).

Stack: [Bun](https://bun.sh) · [moon v2](https://moonrepo.dev) · [Elysia](https://elysiajs.com) + [Eden Treaty](https://elysiajs.com/eden/overview) · React 19 + Vite · TanStack Router/Query · Tailwind CSS 4 + [animate-ui](https://animate-ui.com) · Docker + PostgreSQL 18.

## Structure

| Folder               | What it is                                                            |
| -------------------- | --------------------------------------------------------------------- |
| `apps/web`           | React frontend; Eden Treaty client in `src/lib/api.ts`                |
| `apps/api`           | Elysia backend; `src/app.ts` exports the `App` type (Eden contract)   |
| `packages/config`    | Shared TypeScript presets + oxlint/oxfmt config                       |
| `packages/contracts` | _Placeholder_: shared front↔back TypeBox schemas                      |
| `packages/ui`        | _Placeholder_: shared design system (animate-ui)                      |
| `tools/docker`       | Postgres 18 compose, `.env.example`, Dockerfiles guide                |
| `tools/scripts`      | `link-skills.sh` (skill symlinks + provider adapters)                 |
| `organized-skills`   | Agent skills by domain (`backend`/`frontend`/`shared` = placeholders) |
| `.agents`            | Team conventions + flat skill symlinks (committed)                    |
| `.moon`              | moon v2 workspace + inherited tasks                                   |

## Quick start

```bash
bun install
./tools/scripts/link-skills.sh claude                    # or: cursor, copilot
cp tools/docker/.env.example tools/docker/.env
docker compose -f tools/docker/docker-compose.yml up -d  # PostgreSQL 18
moon run :dev                                            # api :3000, web :5173
```

Verify with `moon check --all`; lint/format with `bun run lint` / `bun run format:check` (formatter ignores live in `.oxfmtignore` — the `ignorePatterns` key inside `oxfmt.json` has no effect in oxfmt).

## End-to-end typing (Eden Treaty)

`apps/api/src/app.ts` exports `type App` without calling `.listen()`, so importing it never boots a server. The web consumes it type-only:

```ts
import { treaty } from "@elysiajs/eden";
import type { App } from "api/app";

export const api = treaty<App>(import.meta.env.VITE_API_URL ?? `${window.location.origin}/api`);
```

Any API route change updates the client type — if `moon run web:typecheck` breaks after touching the API, the change is breaking. In dev, `/api/*` goes through the Vite proxy (no CORS); in production, route `/api/*` at your reverse proxy/ingress, or build with `VITE_API_URL` and enable CORS on the API.

## Agents & skills

The repo only commits what is provider-agnostic. [`AGENTS.md`](AGENTS.md) (root + one per app) is the single source of agent rules; the `CLAUDE.md` symlink is committed because Claude Code doesn't read `AGENTS.md` natively. Everything else a provider needs is generated locally and gitignored:

```bash
./tools/scripts/link-skills.sh claude|cursor|copilot   # generate your provider's adapters
./tools/scripts/link-skills.sh clean                   # remove them
```

Skills live in `organized-skills/<domain>/<skill>/SKILL.md` (source of truth); `.agents/skills/` is a generated flat symlink layer — never edit it by hand, rerun the script after adding a skill. Windows: symlinks require `git config core.symlinks true` and symlink permissions.

## Dependency policy

`bunfig.toml` only installs versions published **at least 3 days ago** (supply-chain protection). If an install fails because of this, wait — don't lower the value. `minimumReleaseAgeExcludes` is the team's conscious exception list.

## First steps after cloning

1. Generate your provider's adapters: `./tools/scripts/link-skills.sh claude` (or `cursor`, `copilot`).
2. Rename the project (root `package.json`, `name:` in `tools/docker/docker-compose.yml`, this README) and set up `tools/docker/.env`.
3. Fill `organized-skills/backend|frontend` with your domain skills and rerun `link-skills.sh`.
4. Fill `packages/contracts` (TypeBox schemas) and `packages/ui` (`npx shadcn@latest add "https://animate-ui.com/r/<component>.json"`).
5. Delete the `.gitkeep` files from folders that now have content and write your context into the `AGENTS.md` files.

## Internal packages

Source-first: create `packages/<name>` as `@repo/<name>` with `exports` pointing to `./src/index.ts` and consume it with `workspace:*` — no build step; Bun runs TS natively, Vite transpiles it, and moon infers the project graph from `package.json`.

## Credits

Design/animation skills from [emilkowalski/skills](https://github.com/emilkowalski/skills); the moon skill is adapted from [hyperb1iss/moonrepo-skill](https://github.com/hyperb1iss/moonrepo-skill).
