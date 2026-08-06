# full-stack-monorepo-elysia-react

> English documentation: [README.md](./README.md)

Template de monorepo full-stack **agnóstico al proveedor de IA**: la infraestructura viene resuelta, el código de dominio queda afuera (placeholders con `.gitkeep`). Funciona igual con Claude Code, Cursor, Codex o Copilot vía [`AGENTS.md`](AGENTS.md).

Stack: [Bun](https://bun.sh) · [moon v2](https://moonrepo.dev) · [Elysia](https://elysiajs.com) + [Eden Treaty](https://elysiajs.com/eden/overview) · React 19 + Vite · TanStack Router/Query · Tailwind CSS 4 + [animate-ui](https://animate-ui.com) · Docker + PostgreSQL 18.

## Estructura

| Carpeta              | Qué es                                                                     |
| -------------------- | -------------------------------------------------------------------------- |
| `apps/web`           | Frontend React; cliente Eden Treaty en `src/lib/api.ts`                    |
| `apps/api`           | Backend Elysia; `src/app.ts` exporta el tipo `App` (contrato de Eden)      |
| `packages/config`    | Presets de TypeScript + config oxlint/oxfmt compartidos                    |
| `packages/contracts` | _Placeholder_: schemas TypeBox compartidos front↔back                      |
| `packages/ui`        | _Placeholder_: design system compartido (animate-ui)                       |
| `tools/docker`       | Compose de Postgres 18, `.env.example`, guía de Dockerfiles                |
| `tools/scripts`      | `link-skills.sh` (symlinks de skills + adaptadores de proveedor)           |
| `organized-skills`   | Skills de agentes por dominio (`backend`/`frontend`/`shared` placeholders) |
| `.agents`            | Convenciones del equipo + symlinks planos de skills (commiteados)          |
| `.moon`              | Workspace moon v2 + tasks heredadas                                        |

## Quick start

```bash
bun install
./tools/scripts/link-skills.sh claude                    # o: cursor, copilot
cp tools/docker/.env.example tools/docker/.env
docker compose -f tools/docker/docker-compose.yml up -d  # PostgreSQL 18
moon run :dev                                            # api :3000, web :5173
```

Verificá con `moon check --all`; lint/format con `bun run lint` / `bun run format:check` (los ignores del formateador viven en `.oxfmtignore` — la clave `ignorePatterns` dentro de `oxfmt.json` no tiene efecto en oxfmt).

## Tipado de punta a punta (Eden Treaty)

`apps/api/src/app.ts` exporta `type App` sin llamar a `.listen()`, así que importarlo nunca arranca un server. La web lo consume type-only:

```ts
import { treaty } from "@elysiajs/eden";
import type { App } from "api/app";

export const api = treaty<App>(import.meta.env.VITE_API_URL ?? `${window.location.origin}/api`);
```

Cualquier cambio de rutas en el API actualiza el tipo del cliente — si `moon run web:typecheck` rompe después de tocar el API, el cambio es breaking. En dev, `/api/*` pasa por el proxy de Vite (sin CORS); en producción, ruteá `/api/*` en tu reverse proxy/ingress, o buildeá con `VITE_API_URL` y habilitá CORS en el API.

## Agentes y skills

El repo solo commitea lo agnóstico. [`AGENTS.md`](AGENTS.md) (raíz + uno por app) es la única fuente de reglas para agentes; el symlink `CLAUDE.md` está commiteado porque Claude Code no lee `AGENTS.md` nativamente. Todo lo demás que necesite un proveedor se genera localmente y va gitignorado:

```bash
./tools/scripts/link-skills.sh claude|cursor|copilot   # genera los adaptadores de tu proveedor
./tools/scripts/link-skills.sh clean                   # los elimina
```

Las skills viven en `organized-skills/<dominio>/<skill>/SKILL.md` (fuente de verdad); `.agents/skills/` es una capa plana de symlinks generada — nunca se edita a mano, corré el script después de agregar una skill. Windows: los symlinks requieren `git config core.symlinks true` y permisos de symlink.

## Política de dependencias

`bunfig.toml` solo instala versiones publicadas hace **al menos 3 días** (protección supply-chain). Si una instalación falla por esto, esperá — no bajes el valor. `minimumReleaseAgeExcludes` es la lista de excepciones conscientes del equipo.

## Primeros pasos al clonar

1. Generá los adaptadores de tu proveedor: `./tools/scripts/link-skills.sh claude` (o `cursor`, `copilot`).
2. Renombrá el proyecto (`package.json` raíz, `name:` en `tools/docker/docker-compose.yml`, este README) y configurá `tools/docker/.env`.
3. Completá `organized-skills/backend|frontend` con tus skills de dominio y corré `link-skills.sh` de nuevo.
4. Llená `packages/contracts` (schemas TypeBox) y `packages/ui` (`npx shadcn@latest add "https://animate-ui.com/r/<componente>.json"`).
5. Borrá los `.gitkeep` de las carpetas que ya tengan contenido y escribí tu contexto en los `AGENTS.md`.

## Paquetes internos

Source-first: creá `packages/<nombre>` como `@repo/<nombre>` con `exports` apuntando a `./src/index.ts` y consumilo con `workspace:*` — sin build; Bun ejecuta TS nativo, Vite lo transpila, y moon infiere el grafo desde los `package.json`.

## Créditos

Skills de diseño/animación de [emilkowalski/skills](https://github.com/emilkowalski/skills); la skill de moon está adaptada de [hyperb1iss/moonrepo-skill](https://github.com/hyperb1iss/moonrepo-skill).
