# apps/api — Backend

Elysia on Bun, with its type exported for Eden Treaty.

## Commands

```bash
moon run api:dev        # bun --watch on :3000 (PORT to change it)
moon run api:build      # bundle to dist/
moon run api:typecheck  # tsc --noEmit
```

## Conventions

- **App/listen separation**: the Elysia instance and `export type App` live in `src/app.ts` (side-effect free); `src/index.ts` only calls `.listen()`. Do not move the type into the listening module.
- **Modular architecture** (NestJS style) as it grows: one module per feature with `common/`, `core/`, `lib/`, `utils/`; each module exposes an Elysia plugin mounted with `.use()` in `app.ts`.
- **Validation**: TypeBox (`t.Object(...)`) on every route with body/params/query; schemas shared with the frontend go in `packages/contracts`.
- Every route change automatically updates the Eden Treaty contract — if `web:typecheck` breaks after touching the API, the change is breaking: review it, don't silence it.
- Configuration via environment variables (`PORT`, Postgres credentials via `.env`); never hardcode.
