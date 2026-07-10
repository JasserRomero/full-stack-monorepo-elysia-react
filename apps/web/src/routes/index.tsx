import { createFileRoute } from "@tanstack/react-router";

export const Route = createFileRoute("/")({
  component: HomePage,
});

function HomePage() {
  return (
    <section>
      <h1>web</h1>
      <p>React + Vite + TanStack Router, orquestado con moon y Bun.</p>
    </section>
  );
}
