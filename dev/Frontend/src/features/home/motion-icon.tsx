import type { LucideIcon } from "lucide-react";
import { cn } from "@/lib/utils";

/** Icon that hops when its shortcut or card is pointed at or touched (home.css). */
export function MotionIcon({ icon: Icon, className }: { icon: LucideIcon; className?: string }) {
  return (
    <span className={cn("home-icon", className)} aria-hidden>
      <Icon />
    </span>
  );
}
