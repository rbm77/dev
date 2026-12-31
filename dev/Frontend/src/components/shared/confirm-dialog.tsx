"use client";

import { useState } from "react";
import { toast } from "sonner";
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
  AlertDialogTrigger,
} from "@/components/ui/alert-dialog";
import { BusyLabel, useBusyAction } from "@/components/shared/busy";
import type { ActionResult } from "@/lib/action-result";

type ConfirmDialogProps = {
  /** Element that opens the dialog (rendered with asChild). */
  trigger: React.ReactNode;
  title: string;
  description: string;
  /** Data of the record, to check it before confirming. */
  details?: readonly { label: string; value: string }[];
  confirmLabel: string;
  destructive?: boolean;
  /** Server Action (usually bound to an id) executed on confirm. */
  action: () => Promise<ActionResult<unknown>>;
  successMessage: string;
  /** Optional warning shown instead of the success message, when the action finished only in part. */
  warningMessage?: (data: unknown) => string | null;
  onSuccess?: () => void;
  /** `onSuccess` opens another page: the dialog stays until then instead of showing the old one again. */
  leavesPage?: boolean;
};

/** Asks for confirmation before deleting, rejecting or approving. */
export function ConfirmDialog({
  trigger,
  title,
  description,
  details,
  confirmLabel,
  destructive = false,
  action,
  successMessage,
  warningMessage,
  onSuccess,
  leavesPage = false,
}: ConfirmDialogProps) {
  const [open, setOpen] = useState(false);
  const [busy, startAction] = useBusyAction();

  function confirm(event: React.MouseEvent) {
    // Keep the dialog open while the action runs.
    event.preventDefault();
    startAction(async () => {
      const result = await action();
      if (result.ok) {
        const warning = warningMessage?.(result.data);
        if (warning) {
          toast.warning(warning);
        } else {
          toast.success(successMessage);
        }
        if (!leavesPage) setOpen(false);
        onSuccess?.();
      } else {
        toast.error(result.error);
      }
    });
  }

  return (
    <AlertDialog open={open} onOpenChange={setOpen}>
      <AlertDialogTrigger asChild>{trigger}</AlertDialogTrigger>
      <AlertDialogContent>
        <AlertDialogHeader>
          <AlertDialogTitle>{title}</AlertDialogTitle>
          <AlertDialogDescription>{description}</AlertDialogDescription>
        </AlertDialogHeader>
        {details && (
          <dl className="divide-y border-y text-base tabular-nums">
            {details.map(({ label, value }) => (
              <div key={label} className="flex justify-between gap-4 py-2">
                <dt className="shrink-0 text-muted-foreground">{label}</dt>
                <dd className="min-w-0 text-right font-medium break-words">{value}</dd>
              </div>
            ))}
          </dl>
        )}
        <AlertDialogFooter>
          <AlertDialogCancel>Cancelar</AlertDialogCancel>
          <AlertDialogAction variant={destructive ? "destructive" : "default"} onClick={confirm} aria-disabled={busy || undefined}>
            <BusyLabel busy={busy} label={confirmLabel} />
          </AlertDialogAction>
        </AlertDialogFooter>
      </AlertDialogContent>
    </AlertDialog>
  );
}
