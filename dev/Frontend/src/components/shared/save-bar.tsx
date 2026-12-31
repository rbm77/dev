"use client";

import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";
import { ActionBar } from "./action-bar";
import { BusyButton } from "./busy";

type SaveBarProps = {
  submitLabel: string;
  /** The list is being saved. */
  busy: boolean;
  /** There are changes that were not saved yet. */
  dirty: boolean;
  onSave: () => void;
  onDiscard: () => void;
};

/** Save/discard bar of the screens that edit a list in place. Same look as FormActions. */
export function SaveBar({ submitLabel, busy, dirty, onSave, onDiscard }: SaveBarProps) {
  return (
    <ActionBar
      // The negative margin takes the space below the page, so the bar does not rise at the end of the scroll.
      className="flex-wrap items-center lg:sticky lg:bottom-0 lg:-mb-10"
      // With changes the notice takes one more line on phones.
      spacerClassName={cn(dirty && "max-sm:h-25")}
    >
      <p role="status" className="text-sm text-muted-foreground empty:hidden max-sm:w-full sm:mr-auto">
        {dirty ? "Hay cambios sin guardar." : ""}
      </p>
      {dirty && (
        <Button variant="outline" onClick={onDiscard}>
          Descartar
        </Button>
      )}
      <BusyButton className="flex-1 sm:flex-none" onClick={onSave} busy={busy} label={submitLabel} />
    </ActionBar>
  );
}
