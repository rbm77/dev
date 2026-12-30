import type { Metadata } from "next";
import { SearchX } from "lucide-react";
import Link from "@/components/shared/link";
import { SystemPage } from "@/components/shared/system-message";
import { Button } from "@/components/ui/button";

export const metadata: Metadata = { title: "Página no encontrada" };

export default function NotFound() {
  return (
    <SystemPage
      icon={SearchX}
      title="Página no encontrada"
      description="La dirección no existe. Revisa que esté bien escrita o vuelve al inicio."
      action={
        <Button asChild>
          <Link href="/">Ir al inicio</Link>
        </Button>
      }
    />
  );
}
