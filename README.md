# full-stack-monorepo-elysia-react

Monorepo full-stack con [Bun](https://bun.sh) como runtime/package manager y [moon](https://moonrepo.dev) como orquestador de tareas.

## Estructura

```
apps/
  web/          # React 19 + Vite + TanStack Router (file-based routing)
  api/          # Elysia (Bun)
packages/
  ts-config/    # tsconfigs compartidos: base.json, bun.json, react.json
  oxc/          # config compartida de oxlint (lint) y oxfmt (format)
tools/
  docker-compose.dev.yml   # infraestructura de desarrollo (DB, colas, etc.)
.moon/
  workspace.yml    # grafo de proyectos (apps/*, packages/*)
  toolchains.yml   # toolchain bun + javascript
```

## Scripts

| Script                 | Qué hace                                        |
| ---------------------- | ----------------------------------------------- |
| `bun run dev`          | Levanta todas las apps en dev (`moon run :dev`) |
| `bun run build`        | Build de todo (`moon run :build`)               |
| `bun run dev:web`      | Solo la web (`moon run web:dev`)                |
| `bun run dev:api`      | Solo la api (`moon run api:dev`)                |
| `bun run typecheck`    | `tsc --noEmit` en todos los proyectos           |
| `bun run lint`         | oxlint con la config de `packages/oxc`          |
| `bun run format`       | oxfmt con la config de `packages/oxc`           |
| `bun run format:check` | Verifica formato sin escribir                   |

En dev, la web (`:5173`) proxea `/api/*` hacia la API de Elysia (`:3000`).

## Cómo consumir paquetes internos (`packages/*`)

Patrón **source-first / internal packages** — los paquetes exportan TypeScript fuente, sin build:

1. Crea `packages/<nombre>` con nombre `@repo/<nombre>` y apunta `exports` al fuente:

   ```jsonc
   // packages/logger/package.json
   {
     "name": "@repo/logger",
     "version": "0.0.0",
     "private": true,
     "exports": { ".": "./src/index.ts" },
   }
   ```

2. Consúmelo desde una app con el protocolo workspace:

   ```jsonc
   // apps/api/package.json
   { "dependencies": { "@repo/logger": "workspace:*" } }
   ```

3. `bun install` y listo. Bun ejecuta TS nativamente (api) y Vite lo transpila (web),
   así que **los paquetes internos nunca se compilan** y los tipos fluyen directo del
   fuente. Aplica igual para futuros `@repo/ui`, `@repo/db`, `@repo/utils`, etc.
   Solo agrega un paso de build si algún día publicas el paquete a npm.

Los paquetes con tareas propias (tests, codegen) pueden declarar un `moon.yml`;
moon infiere las dependencias entre proyectos desde los `package.json`.
