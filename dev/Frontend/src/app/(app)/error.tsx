"use client";

import { RotateCw, TriangleAlert } from "lucide-react";
import { useNavigationTransition } from "@/components/shared/busy";
import Link from "@/components/shared/link";
import { Button } from "@/components/ui/button";
import { SystemMessage } from "@/components/shared/system-message";

// Production errors from Server Components arrive with a generic message, so a
// fixed, friendly text is shown instead of error.message.
export default function AppError({ retry }: { error: Error & { digest?: string }; retry: () => void }) {
  const startRetry = useNavigationTransition();

  return (
    <SystemMessage
      icon={TriangleAlert}
      title="No se pudo cargar esta sección"
      description="Ocurrió un problema al comunicarse con el servidor. Intenta de nuevo en unos momentos."
      action={
        <>
          <Button onClick={() => startRetry(() => retry())}>
            <RotateCw aria-hidden />
            Reintentar
          </Button>
          <Button asChild variant="outline">
            <Link href="/">Ir al inicio</Link>
          </Button>
        </>
      }
    />
  );
}
