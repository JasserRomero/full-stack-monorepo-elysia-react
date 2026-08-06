import { useQuery } from "@tanstack/react-query";
import { createFileRoute } from "@tanstack/react-router";
import { api } from "../lib/api";

export const Route = createFileRoute("/")({
  component: HomePage,
});

// Demo of the Eden Treaty + TanStack Query integration: a fully typed
// request to the API's /health endpoint. `data` is inferred from the
// Elysia route definition — no hand-written response types.
function HomePage() {
  const health = useQuery({
    queryKey: ["health"],
    queryFn: async () => {
      const { data, error } = await api.health.get();
      if (error) throw error;
      return data;
    },
  });

  return (
    <section className="mx-auto flex max-w-xl flex-col gap-3 p-8">
      <h1 className="text-3xl font-bold">web</h1>
      <p className="text-neutral-600">
        React + Vite + TanStack Router + Query, orchestrated with moon and Bun.
      </p>
      <p className="text-sm">
        API health (via Eden Treaty):{" "}
        {health.isPending ? (
          <span className="text-neutral-400">checking…</span>
        ) : health.isError ? (
          <span className="text-red-600">offline</span>
        ) : (
          <span className="font-mono text-green-600">{health.data.status}</span>
        )}
      </p>
    </section>
  );
}
