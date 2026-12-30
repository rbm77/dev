import { Badge } from "@/components/ui/badge";
import { cn } from "@/lib/utils";

export type StatusTone = "success" | "warning" | "danger" | "neutral" | "info";

const TONE_CLASSES: Record<StatusTone, string> = {
  success: "bg-success-muted text-success",
  warning: "bg-warning-muted text-warning",
  danger: "bg-destructive-muted text-destructive",
  // Darker than bg-muted, which is the row color under the cursor.
  neutral: "bg-neutral-muted text-muted-foreground",
  info: "bg-info-muted text-info",
};

export function StatusBadge({ tone, children }: { tone: StatusTone; children: React.ReactNode }) {
  return (
    // One width for every text ("Por validar" and "Completado" are the longest), so they line up in lists.
    <Badge className={cn("w-20 justify-center px-0", TONE_CLASSES[tone])}>
      {children}
    </Badge>
  );
}

/** Common "Activo / Inactivo" badge used across catalogs ("Activa" for feminine nouns). */
export function ActiveBadge({ active, feminine = false }: { active: boolean; feminine?: boolean }) {
  const ending = feminine ? "a" : "o";
  return (
    <StatusBadge tone={active ? "success" : "neutral"}>{active ? `Activ${ending}` : `Inactiv${ending}`}</StatusBadge>
  );
}
