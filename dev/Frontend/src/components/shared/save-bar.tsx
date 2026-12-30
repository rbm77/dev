"use client";

import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";
import { ActionBar } from "./action-bar";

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
    <ActionBar
      // The negative margin takes the space below the page, so the bar does not rise at the end of the scroll.
      className="flex-wrap items-center lg:sticky lg:bottom-0 lg:-mb-10"
      // With changes the notice takes one more line on phones.
      spacerClassName={cn(dirty && !pending && "max-sm:h-25")}
    >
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
    </ActionBar>
  );
}
