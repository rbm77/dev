import { Skeleton } from "@/components/ui/skeleton";

/** Same size as the pending panel, so nothing moves when it loads. */
export function PendingSkeleton() {
  return (
    <div
      aria-busy="true"
      aria-label="Cargando pendientes"
      className="divide-y rounded-xl border bg-card lg:flex lg:divide-x lg:divide-y-0"
    >
      {Array.from({ length: 4 }, (_, index) => (
        <div key={index} className="flex min-h-16 items-center gap-3 px-4 lg:h-33 lg:flex-1 lg:flex-col lg:items-start lg:p-5">
          <Skeleton className="h-4 w-2/5 lg:order-2 lg:w-4/5" />
          <Skeleton className="ml-auto h-6 w-8 lg:ml-0" />
        </div>
      ))}
    </div>
  );
}

export function HomeSkeleton() {
  return (
    <div aria-busy="true" aria-label="Cargando">
      <Skeleton className="mb-7 h-8 w-48 lg:mb-9" />
      <Skeleton className="mb-3 h-5 w-28" />
      <PendingSkeleton />
      <Skeleton className="mt-8 mb-3 h-5 w-28 lg:mt-10" />
      <div className="divide-y rounded-xl border bg-card md:hidden">
        {Array.from({ length: 6 }, (_, index) => (
          <div key={index} className="flex h-16 items-center gap-3 px-4">
            <Skeleton className="size-5" />
            <Skeleton className="h-4 w-2/5" />
          </div>
        ))}
      </div>
    </div>
  );
}
