"use client";

import { Loader2, type LucideIcon } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Tooltip, TooltipContent, TooltipTrigger } from "@/components/ui/tooltip";

type RowActionProps = {
  icon: LucideIcon;
  label: string;
  onClick: () => void;
  /** Shows that the action is running and blocks a second click. */
  pending?: boolean;
};

/** Icon button for list rows, with a tooltip on desktop and an accessible label. */
export function RowAction({ icon: Icon, label, onClick, pending = false }: RowActionProps) {
  return (
    <Tooltip>
      <TooltipTrigger asChild>
        <Button variant="ghost" size="icon" aria-label={label} onClick={onClick} disabled={pending}>
          {pending ? <Loader2 className="animate-spin" aria-hidden /> : <Icon aria-hidden />}
        </Button>
      </TooltipTrigger>
      <TooltipContent>{label}</TooltipContent>
    </Tooltip>
  );
}
