"use client";

import { BusyButton } from "@/components/shared/busy";
import { Button } from "@/components/ui/button";
import { Dialog, DialogClose, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { ResponsiveDialogContent } from "@/components/shared/responsive-dialog";

type FormDialogProps = {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  title: string;
  description?: string;
  onSubmit: (event?: React.BaseSyntheticEvent) => void;
  submitLabel?: string;
  /** The form is being saved. */
  busy: boolean;
  children: React.ReactNode;
};

/** Small create/edit form in a dialog (bottom sheet on phones). */
export function FormDialog({
  open,
  onOpenChange,
  title,
  description,
  onSubmit,
  submitLabel = "Guardar",
  busy,
  children,
}: FormDialogProps) {
  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <ResponsiveDialogContent>
        <form onSubmit={onSubmit} noValidate className="flex flex-col gap-6">
          <DialogHeader>
            <DialogTitle>{title}</DialogTitle>
            {description ? (
              <DialogDescription>{description}</DialogDescription>
            ) : (
              <DialogDescription className="sr-only">{title}</DialogDescription>
            )}
          </DialogHeader>
          <div className="flex flex-col gap-5">{children}</div>
          <DialogFooter>
            <DialogClose asChild>
              <Button type="button" variant="outline">
                Cancelar
              </Button>
            </DialogClose>
            <BusyButton type="submit" busy={busy} label={submitLabel} />
          </DialogFooter>
        </form>
      </ResponsiveDialogContent>
    </Dialog>
  );
}
