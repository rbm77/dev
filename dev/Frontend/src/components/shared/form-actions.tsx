import Link from "next/link";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { ActionBar } from "./action-bar";

type FormActionsProps = {
  submitLabel: string;
  pending: boolean;
  /** Where "Cancelar" goes. Omit to hide the button. */
  cancelHref?: string;
};

/**
 * Save/cancel bar of full-page forms. On phones it stays fixed above the
 * bottom navigation so the main action is always reachable.
 */
export function FormActions({ submitLabel, pending, cancelHref }: FormActionsProps) {
  return (
    <ActionBar className="lg:static lg:mt-6 lg:border-0 lg:bg-transparent lg:py-0">
      {cancelHref && (
        <Button asChild variant="outline" disabled={pending}>
          <Link href={cancelHref}>Cancelar</Link>
        </Button>
      )}
      <Button type="submit" className="flex-1 sm:flex-none" disabled={pending}>
        {pending && <Loader2 className="animate-spin" aria-hidden />}
        {pending ? "Guardando…" : submitLabel}
      </Button>
    </ActionBar>
  );
}
