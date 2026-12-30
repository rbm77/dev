import { SearchX } from "lucide-react";
import Link from "@/components/shared/link";
import { SystemMessage } from "@/components/shared/system-message";
import { Button } from "@/components/ui/button";

/** A record that does not exist: the menu stays visible, unlike the 404 of unknown addresses. */
export default function RecordNotFound() {
  return (
    <SystemMessage
      icon={SearchX}
      title="No encontramos este registro"
      description="Es posible que se haya eliminado o que el enlace esté incompleto."
      action={
        <Button asChild>
          <Link href="/">Ir al inicio</Link>
        </Button>
      }
    />
  );
}
