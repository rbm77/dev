import { Skeleton } from "@/components/ui/skeleton";

/** Same blocks and heights as the profile page. */
export default function Loading() {
  return (
    <div aria-busy="true" aria-label="Cargando">
      <Skeleton className="mb-5 h-8 w-36 lg:mb-6 lg:h-9" />
      <div className="flex flex-col gap-6">
        <Skeleton className="h-[9.25rem] w-full rounded-xl sm:h-24" />
        <Skeleton className="h-[42rem] w-full rounded-xl md:h-[27rem]" />
      </div>
    </div>
  );
}
