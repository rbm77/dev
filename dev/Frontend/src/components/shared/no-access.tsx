import { ShieldX } from "lucide-react";
import Link from "@/components/shared/link";
import { Button } from "@/components/ui/button";
import { SystemMessage } from "./system-message";

/** Shown when the user opens a section their role cannot access. */
export function NoAccess() {
  return (
    <SystemMessage
      icon={ShieldX}
      title="No tienes acceso a esta sección"
      description="Tu rol no tiene permiso para ver esta información. Si crees que es un error, comunícate con el administrador."
      action={
        <Button asChild>
          <Link href="/">Ir al inicio</Link>
        </Button>
      }
    />
  );
}
