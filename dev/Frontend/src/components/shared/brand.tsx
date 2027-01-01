import { BusFront } from "lucide-react";
import { cn } from "@/lib/utils";

export function BrandMark({ className }: { className?: string }) {
  return (
    <span
      className={cn(
        "flex size-7 shrink-0 items-center justify-center",
        className,
      )}
    >
      <BusFront className="size-full" aria-hidden />
    </span>
  );
}

// From this length on, the name uses a smaller letter.
const LONG_NAME = 18;

/** Icon with the name of the company, in two lines at most, or the name of the application without one. */
export function Brand({ name = "Buslogix", className }: { name?: string; className?: string }) {
  return (
    <span className={cn("flex min-w-0 items-center gap-2.5", className)}>
      <BrandMark />
      <span
        className={cn(
          "line-clamp-2 min-w-0 font-heading leading-tight font-bold wrap-anywhere",
          name.length > LONG_NAME ? "text-[0.9375rem]" : "text-lg",
        )}
      >
        {name}
      </span>
    </span>
  );
}

/** Signature of the application at the end of the menus: the bus at the end of its route, the product with its version, and the year with its owner. */
export function BrandSignature({ version, year, className }: { version: string; year: string; className?: string }) {
  return (
    <div className={className}>
      <div className="flex items-center gap-2" aria-hidden>
        <span className="size-[7px] shrink-0 rounded-full bg-primary" />
        <span className="h-0.5 flex-1 rounded-full bg-linear-to-r from-primary to-primary/25" />
        <BrandMark className="size-6" />
      </div>
      <p className="mt-2.5 flex items-baseline justify-between gap-2 whitespace-nowrap">
        {/* Same letter size as the options of the menu. */}
        <span className="text-[0.9375rem] leading-tight font-medium lg:text-sm">Buslogix v{version}</span>
        <span className="text-xs text-muted-foreground">© {year} BM Code</span>
      </p>
    </div>
  );
}
