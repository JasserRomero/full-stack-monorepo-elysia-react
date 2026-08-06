# full-stack-monorepo-elysia-react

> English documentation: [README.md](./README.md)

Template de monorepo full-stack **agnóstico al proveedor de IA**: funciona igual con Claude Code, Cursor, Codex o Copilot vía [`AGENTS.md`](AGENTS.md). Es un punto de partida, no una app final: la infraestructura viene resuelta (Elysia ↔ React con tipado de punta a punta, moon, Docker, Postgres) y todo lo que depende del dominio de cada proyecto queda como placeholder.

Stack: [Bun](https://bun.sh) · [moon v2](https://moonrepo.dev) · [Elysia](https://elysiajs.com) + [Eden Treaty](https://elysiajs.com/eden/overview) · React 19 + Vite · TanStack Router/Query · Tailwind CSS 4 + [animate-ui](https://animate-ui.com) · Docker + PostgreSQL 18.

## Estructura

| Carpeta              | Qué es                                                                                                                          |
| -------------------- | ------------------------------------------------------------------------------------------------------------------------------- |
| `apps/web`           | Frontend: React + Vite + TanStack Router/Query + Tailwind, cliente Eden Treaty en `src/lib/api.ts`                              |
| `apps/api`           | Backend: Elysia sobre Bun; `src/app.ts` define la app y exporta el tipo `App` (el contrato de Eden)                             |
| `packages/config`    | Config compartida: presets de TypeScript y oxlint/oxfmt                                                                         |
| `packages/contracts` | _Placeholder_ (`.gitkeep`): schemas TypeBox compartidos front↔back                                                              |
| `packages/ui`        | _Placeholder_ (`.gitkeep`): design system compartido (componentes animate-ui)                                                   |
| `tools/docker`       | docker-compose (Postgres 18), `.env.example`, guía moon↔Docker; `postgres/init/` es _placeholder_ para scripts `.sql` iniciales |
| `tools/scripts`      | Utilidades del repo (`link-skills.sh`)                                                                                          |
| `organized-skills`   | Skills de agentes agrupadas por dominio; `backend/`, `frontend/` y `shared/` son _placeholders_                                 |
| `.agents`            | Convenciones del equipo + symlinks planos a las skills                                                                          |
| `.moon`              | Workspace moon v2 (`workspace.yml`, `toolchains.yml`, tasks heredadas en `tasks/`)                                              |

## Entorno local

```bash
bun install                                              # workspace completo
cp tools/docker/.env.example tools/docker/.env           # credenciales de Postgres
docker compose -f tools/docker/docker-compose.yml up -d  # PostgreSQL 18
moon run :dev                                            # api en :3000, web en :5173
```

La web proxea `/api/*` → `:3000`; el cliente Eden Treaty (`apps/web/src/lib/api.ts`) pasa por ese proxy, así que en dev no hay CORS. Verificación completa: `moon check --all`.

## Tipado de punta a punta (Eden Treaty)

`apps/api/src/app.ts` define las rutas y exporta `type App` (sin `.listen()`, para que importarlo no arranque un server). La web lo consume type-only:

```ts
import { treaty } from "@elysiajs/eden";
import type { App } from "api/app";

export const api = treaty<App>(`${window.location.origin}/api`);
```

Cualquier cambio de rutas en el API se refleja en el tipo del cliente: si `moon run web:typecheck` rompe después de tocar el API, ese cambio es breaking.

## AGENTS.md + skills

- [`AGENTS.md`](AGENTS.md) (raíz) es la única fuente de reglas para agentes. Cada app tiene su propio `AGENTS.md` con reglas específicas.
- Las skills viven en `organized-skills/<dominio>/<skill>/SKILL.md` (fuente de verdad, agrupadas para humanos) y se exponen planas en `.agents/skills/` (symlinks hacia `organized-skills/`, commiteados), porque la mayoría de las herramientas solo escanea el primer nivel. La capa la genera `tools/scripts/link-skills.sh` — **nunca se edita a mano**.
- **Nota para Windows**: los symlinks requieren `git config core.symlinks true` y permisos de symlink (Modo Desarrollador o admin) para que el checkout funcione.
- **Para agregar una skill de dominio** cuando uses este template en un proyecto real: crea `organized-skills/backend/mi-skill/SKILL.md` (o el dominio que toque) y corre `tools/scripts/link-skills.sh` — el script es idempotente.

## Trabajar con tu proveedor de IA

El repo solo commitea lo agnóstico (`AGENTS.md`, `.agents/`, `organized-skills/`). Todo lo que necesita un proveedor de IA concreto se **genera localmente y va gitignorado** — después de clonar, corre el script de tu proveedor:

```bash
./tools/scripts/link-skills.sh claude    # o: cursor, copilot
./tools/scripts/link-skills.sh clean     # elimina todos los adaptadores generados
```

| Proveedor | Genera                                              | Nota                                                                                        |
| --------- | --------------------------------------------------- | ------------------------------------------------------------------------------------------- |
| `claude`  | `.claude/skills/` (symlinks) + `CLAUDE.md` si falta | `CLAUDE.md` viene commiteado: Claude Code **no** lee `AGENTS.md` nativamente                |
| `cursor`  | `.cursorrules` → `AGENTS.md`                        | Fallback legacy opcional — Cursor moderno (≥0.48) lee `AGENTS.md` nativo en todos los modos |
| `copilot` | `.github/copilot-instructions.md` → `../AGENTS.md`  | Fallback opcional — el coding agent de Copilot y VS Code leen `AGENTS.md` nativo            |

La excepción a la regla: el symlink `CLAUDE.md` **sí** está commiteado, porque Claude Code es la única herramienta grande que todavía no lee `AGENTS.md` nativamente (el symlink es el workaround documentado oficialmente por Anthropic). Si eso cambia, borralo y dejá que `link-skills.sh claude` genere el fallback.

## Política de `minimumReleaseAge`

`bunfig.toml` solo permite instalar versiones publicadas hace **al menos 3 días**. Es protección contra ataques de supply-chain: los paquetes comprometidos suelen detectarse y retirarse en las primeras horas. Si una instalación falla por esto, la respuesta correcta es esperar — no bajar el valor. `minimumReleaseAgeExcludes` es la lista de excepciones conscientes del equipo; revisala con criterio antes de agregar nada.

## Primeros pasos al clonar el template

1. Generar los adaptadores locales de tu proveedor de IA: `./tools/scripts/link-skills.sh claude` (o `cursor`, `copilot`).
2. Renombrar el proyecto (`package.json` raíz, `name:` en `tools/docker/docker-compose.yml`, este README).
3. Copiar `tools/docker/.env.example` a `tools/docker/.env` con credenciales reales.
4. Completar `organized-skills/backend/` y `organized-skills/frontend/` con las skills del dominio real y correr `tools/scripts/link-skills.sh`.
5. Llenar `packages/contracts` (schemas TypeBox) y `packages/ui` (componentes animate-ui: `npx shadcn@latest add "https://animate-ui.com/r/<componente>.json"`).
6. Borrar los `.gitkeep` de las carpetas que ya tengan contenido.
7. Escribir el contexto del proyecto en los `AGENTS.md` (raíz y por app).

## Paquetes internos (`packages/*`)

Patrón **source-first**: los paquetes exportan TypeScript fuente, sin build. Crea `packages/<nombre>` como `@repo/<nombre>` con `exports` apuntando a `./src/index.ts`, consúmelo con `"@repo/<nombre>": "workspace:*"`, y listo: Bun ejecuta TS nativo (api) y Vite lo transpila (web). moon infiere las dependencias entre proyectos desde los `package.json`.

## Notas de tooling

- Lint/format corren con oxc (`oxlint`/`oxfmt`) usando la config de `packages/config/oxc/`.
- Los ignores del formateador viven en `.oxfmtignore` (pasado explícitamente vía `--ignore-path` junto con `.gitignore` en los scripts del `package.json` raíz). La clave `ignorePatterns` dentro de `oxfmt.json` no tiene efecto en oxfmt — por eso existe el archivo de ignore dedicado.

## Créditos

Este template partió de [JasserRomero/full-stack-monorepo-elysia-react](https://github.com/JasserRomero/full-stack-monorepo-elysia-react) como base de la integración Elysia ↔ React, reestructurado hacia moonrepo v2 + arquitectura modular. Las skills de diseño/animación son de [emilkowalski/skills](https://github.com/emilkowalski/skills) y la skill de moon está adaptada de [hyperb1iss/moonrepo-skill](https://github.com/hyperb1iss/moonrepo-skill).
