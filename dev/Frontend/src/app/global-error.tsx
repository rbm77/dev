"use client";

import "./globals.css";
import { TriangleAlert } from "lucide-react";
import { SystemPage } from "@/components/shared/system-message";
import { Button } from "@/components/ui/button";

// Replaces the root layout when it fails, so it brings its own html/body.
export default function GlobalError({ retry }: { error: Error & { digest?: string }; retry: () => void }) {
  return (
    <html lang="es">
      <body className="font-sans antialiased">
        <title>Error · Buslogix</title>
        <SystemPage
          icon={TriangleAlert}
          title="Algo salió mal"
          description="Ocurrió un error inesperado. Intenta de nuevo; si el problema continúa, vuelve más tarde."
          action={<Button onClick={() => retry()}>Reintentar</Button>}
        />
      </body>
    </html>
  );
}
