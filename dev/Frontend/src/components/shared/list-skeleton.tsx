import { Skeleton } from "@/components/ui/skeleton";

/** Placeholder rows shown while list results load (filters stay usable). */
export function ResultsSkeleton({ rows = 6 }: { rows?: number }) {
  return (
    <div aria-busy="true" aria-label="Cargando resultados" className="divide-y overflow-hidden rounded-xl border bg-card">
      <div className="hidden h-11 border-b-table-header-border bg-table-header md:block" />
      {Array.from({ length: rows }, (_, index) => (
        <div key={index} className="flex h-[4.75rem] flex-col justify-center gap-2 px-4 md:h-12">
          <Skeleton className="h-4 w-2/5" />
          <Skeleton className="h-3 w-3/5 md:hidden" />
        </div>
      ))}
    </div>
  );
}

/** Placeholder shown while a whole page loads (header, filters and rows). */
export function ListSkeleton({ rows = 6 }: { rows?: number }) {
  return (
    <div aria-busy="true" aria-label="Cargando" className="flex flex-col gap-5">
      <div className="flex flex-col gap-2">
        <Skeleton className="h-8 w-48" />
        <Skeleton className="h-4 w-72 max-w-full" />
      </div>
      <Skeleton className="h-11 w-full md:h-10 md:w-72" />
      <ResultsSkeleton rows={rows} />
    </div>
  );
}
