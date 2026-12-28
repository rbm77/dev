"use client";

import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";

type SaveBarProps = {
  submitLabel: string;
  /** There are changes that were not saved yet. */
  dirty: boolean;
  pending: boolean;
  onSave: () => void;
  onDiscard: () => void;
};

/** Save/discard bar of the screens that edit a list in place. Same look as FormActions. */
export function SaveBar({ submitLabel, dirty, pending, onSave, onDiscard }: SaveBarProps) {
  return (
    <div className="sticky bottom-[calc(4rem+env(safe-area-inset-bottom))] z-20 -mx-4 flex flex-wrap items-center gap-2 border-t bg-background px-4 py-3 sm:justify-end lg:bottom-0 lg:mx-0 lg:px-0">
      <p role="status" className="text-sm text-muted-foreground empty:hidden max-sm:w-full sm:mr-auto">
        {dirty && !pending ? "Hay cambios sin guardar." : ""}
      </p>
      {dirty && (
        <Button variant="outline" disabled={pending} onClick={onDiscard}>
          Descartar
        </Button>
      )}
      <Button className="flex-1 sm:flex-none" disabled={pending} onClick={onSave}>
        {pending && <Loader2 className="animate-spin" aria-hidden />}
        {pending ? "Guardando…" : submitLabel}
      </Button>
    </div>
  );
}
