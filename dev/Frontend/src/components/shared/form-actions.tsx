import Link from "@/components/shared/link";
import { Button } from "@/components/ui/button";
import { ActionBar } from "./action-bar";
import { BusyButton } from "./busy";

type FormActionsProps = {
  submitLabel: string;
  /** The form is being saved. */
  busy: boolean;
  /** Where "Cancelar" goes. Omit to hide the button. */
  cancelHref?: string;
};

/**
 * Save/cancel bar of full-page forms. On phones it stays fixed above the
 * bottom navigation so the main action is always reachable.
 */
export function FormActions({ submitLabel, busy, cancelHref }: FormActionsProps) {
  return (
    <ActionBar className="lg:static lg:mt-6 lg:border-0 lg:bg-transparent lg:py-0">
      {cancelHref && (
        <Button asChild variant="outline">
          <Link href={cancelHref}>Cancelar</Link>
        </Button>
      )}
      <BusyButton type="submit" className="flex-1 sm:flex-none" busy={busy} label={submitLabel} />
    </ActionBar>
  );
}
