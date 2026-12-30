import { Skeleton } from "@/components/ui/skeleton";
import { cn } from "@/lib/utils";

// Layout shared with the real cards, so nothing moves when they load. On phones the main card
// takes a full row and the others share the next one (two per row on very narrow phones).
export const PENDING_LIST = "flex flex-wrap gap-2.5 md:flex-nowrap md:gap-4";
export const PENDING_MAIN = "min-h-37 min-w-0 basis-full md:min-h-43 md:flex-[1.5_1_0%]";
export const PENDING_ITEM = "min-h-25 min-w-0 flex-1 max-[379px]:basis-[40%] md:min-h-43";

export function PendingSkeleton() {
  return (
    <div aria-busy="true" aria-label="Cargando pendientes" className={PENDING_LIST}>
      {Array.from({ length: 4 }, (_, index) => (
        <div
          key={index}
          className={cn(
            "flex flex-col justify-between rounded-xl border bg-card p-3 md:p-4.5",
            index === 0 ? PENDING_MAIN : PENDING_ITEM,
          )}
        >
          <Skeleton className="h-8 w-10" />
          <Skeleton className="h-4 w-4/5" />
        </div>
      ))}
    </div>
  );
}

export function HomeSkeleton() {
  return (
    <div aria-busy="true" aria-label="Cargando">
      <div className="mb-7 h-51 rounded-2xl charcoal sm:h-40 md:h-43 lg:mb-8" />
      <Skeleton className="mb-3 h-5 w-28" />
      <PendingSkeleton />
      <Skeleton className="mt-8 mb-3 h-5 w-28 lg:mt-10" />
      <div className="grid grid-cols-2 gap-2.5 md:gap-4 xl:grid-cols-3">
        {Array.from({ length: 6 }, (_, index) => (
          <div key={index} className="h-32 rounded-xl border bg-card p-3.5 md:h-44 md:p-4.5">
            <Skeleton className="size-10" />
            <Skeleton className="mt-3 h-4 w-3/5" />
          </div>
        ))}
      </div>
    </div>
  );
}
