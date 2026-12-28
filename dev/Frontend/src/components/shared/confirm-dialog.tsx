"use client";

import { useState, useTransition } from "react";
import { useRouter } from "next/navigation";
import { Loader2 } from "lucide-react";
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
  /** Optional link shown as an action in the success toast, built from the action's data (e.g. the new id). */
  successLink?: (data: unknown) => { href: string; label: string } | null;
  onSuccess?: () => void;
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
  successLink,
  onSuccess,
}: ConfirmDialogProps) {
  const router = useRouter();
  const [open, setOpen] = useState(false);
  const [isPending, startTransition] = useTransition();

  function confirm(event: React.MouseEvent) {
    // Keep the dialog open while the action runs.
    event.preventDefault();
    startTransition(async () => {
      const result = await action();
      if (result.ok) {
        const warning = warningMessage?.(result.data);
        if (warning) {
          toast.warning(warning);
        } else {
          const link = successLink?.(result.data);
          toast.success(
            successMessage,
            link ? { action: { label: link.label, onClick: () => router.push(link.href) } } : undefined,
          );
        }
        setOpen(false);
        onSuccess?.();
      } else {
        toast.error(result.error);
      }
    });
  }

  return (
    <AlertDialog open={open} onOpenChange={(value) => !isPending && setOpen(value)}>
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
          <AlertDialogCancel disabled={isPending}>Cancelar</AlertDialogCancel>
          <AlertDialogAction variant={destructive ? "destructive" : "default"} disabled={isPending} onClick={confirm}>
            {isPending && <Loader2 className="animate-spin" aria-hidden />}
            {isPending ? "Procesando…" : confirmLabel}
          </AlertDialogAction>
        </AlertDialogFooter>
      </AlertDialogContent>
    </AlertDialog>
  );
}
