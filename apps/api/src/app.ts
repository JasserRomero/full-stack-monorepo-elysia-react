import { Elysia } from "elysia";

// App definition only — no .listen() here. Keeping this module side-effect free
// lets the web app import `App` (type-only) for Eden Treaty without booting a server.
export const app = new Elysia()
  .get("/", () => ({ message: "Hello from Elysia 🦊" }))
  .get("/health", () => ({ status: "ok" }));

export type App = typeof app;
