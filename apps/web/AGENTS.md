# apps/web — Frontend

React 19 + Vite + TanStack Router/Query + Tailwind CSS 4, with React Compiler enabled.

## Commands

```bash
moon run web:dev        # dev server on :5173 (proxy /api/* → :3000)
moon run web:build      # production build
moon run web:typecheck  # tsc --noEmit
```

## Conventions

- **Routing**: file-based with TanStack Router. Routes live in `src/routes/`; `src/routeTree.gen.ts` is generated — never edit it by hand.
- **Data fetching**: TanStack Query + Eden Treaty. The typed client lives in `src/lib/api.ts` and is imported from there; do not create loose `treaty()` instances or use raw `fetch` against the API.
- The API type is imported type-only: `import type { App } from "api/app"`. Never import values from `api` (that would pull server code into the client bundle).
- **Queries**: descriptive, stable keys (`["health"]`, `["users", id]`); invalidate by key after mutations.
- **Styling**: Tailwind CSS 4 (CSS-first config in `src/index.css`). animate-ui components are added with the shadcn CLI and live copied into the project (shared design system → `packages/ui`).
- In dev, the API is always consumed through Vite's `/api/*` proxy (no CORS).
