import { treaty } from "@elysiajs/eden";
import type { App } from "api/app";

// End-to-end typed client for the Elysia API (Eden Treaty).
// Default: same-origin /api — the Vite dev proxy serves it in development; in
// production, route /api/* to the API at your reverse proxy/ingress. Set
// VITE_API_URL at build time to target another API origin (requires CORS).
export const api = treaty<App>(import.meta.env.VITE_API_URL ?? `${window.location.origin}/api`);
