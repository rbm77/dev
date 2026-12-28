import type { Metadata } from "next";
import { WifiOff } from "lucide-react";
import { SystemPage } from "@/components/shared/system-message";
import { Button } from "@/components/ui/button";

export const metadata: Metadata = { title: "Sin conexión" };

// Cached by the service worker and shown when a page cannot be loaded offline.
// Works without JavaScript: "Reintentar" is a plain link that hits the network again.
export default function OfflinePage() {
  return (
    <SystemPage
      icon={WifiOff}
      title="Sin conexión"
      description="No pudimos conectarnos a internet. Revisa tu conexión y vuelve a intentarlo."
      action={
        <Button asChild>
          {/* eslint-disable-next-line @next/next/no-html-link-for-pages -- full reload on purpose */}
          <a href="/">Reintentar</a>
        </Button>
      }
    />
  );
}
