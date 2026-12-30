"use client";

import { Loader2, type LucideIcon } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Tooltip, TooltipContent, TooltipTrigger } from "@/components/ui/tooltip";
import { cn } from "@/lib/utils";

type RowActionProps = Omit<React.ComponentProps<typeof Button>, "variant" | "size" | "asChild" | "children"> & {
  icon: LucideIcon;
  label: string;
  /** Deletes or removes something: the icon turns red under the cursor. */
  destructive?: boolean;
  /** Shows that the action is running and blocks a second click. */
  pending?: boolean;
};

/**
 * Icon button for list rows, with a tooltip on desktop and an accessible label.
 * It also works as the trigger of a dialog.
 */
export function RowAction({ icon: Icon, label, destructive = false, pending = false, className, ...props }: RowActionProps) {
  return (
    <Tooltip>
      <TooltipTrigger
        asChild
        onFocus={(event) => {
          // Closing a dialog returns the focus here; the tooltip only opens if the keyboard is in use.
          if (!event.currentTarget.matches(":focus-visible")) event.preventDefault();
        }}
      >
        <Button
          {...props}
          variant="action"
          size="icon"
          aria-label={label}
          disabled={pending}
          className={cn(
            destructive && "hover:text-destructive active:text-destructive aria-expanded:text-destructive",
            className,
          )}
        >
          {pending ? <Loader2 className="animate-spin" aria-hidden /> : <Icon aria-hidden />}
        </Button>
      </TooltipTrigger>
      <TooltipContent>{label}</TooltipContent>
    </Tooltip>
  );
}
