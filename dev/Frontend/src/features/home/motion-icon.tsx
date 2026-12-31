import {
  Banknote,
  Building2,
  CarFront,
  GraduationCap,
  Receipt,
  Route,
  TriangleAlert,
  Wallet,
  Wrench,
  type LucideIcon,
} from "lucide-react";
import { cn } from "@/lib/utils";

/** Movement of each icon when its shortcut or card is pointed at (home.css). The others hop. */
const MOVES = new Map<LucideIcon, string>([
  [Wallet, "tilt"],
  [CarFront, "tilt"],
  [TriangleAlert, "tilt"],
  [Route, "tilt"],
  [GraduationCap, "toss"],
  [Receipt, "feed"],
  [Building2, "grow"],
  [Banknote, "flip"],
  [Wrench, "turn"],
]);

export function MotionIcon({ icon: Icon, className }: { icon: LucideIcon; className?: string }) {
  return (
    <span className={cn("home-icon", className)} data-move={MOVES.get(Icon) ?? "hop"} aria-hidden>
      <Icon />
    </span>
  );
}
