import { Elysia } from "elysia";

const app = new Elysia()
  .get("/", () => ({ message: "Hello from Elysia 🦊" }))
  .get("/health", () => ({ status: "ok" }))
  .listen(Number(process.env.PORT ?? 3000));

console.log(`🦊 API running at http://${app.server?.hostname}:${app.server?.port}`);

export type App = typeof app;
