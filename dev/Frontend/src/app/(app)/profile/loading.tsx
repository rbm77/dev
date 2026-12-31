import { CardSkeleton, FormSkeleton, PageSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <PageSkeleton title="Mi perfil">
      <CardSkeleton lines={1} className="mb-6 max-sm:min-h-37.5 sm:min-h-24.5" />
      <FormSkeleton sections={[{ fields: ["half", "half", "half", "half", "half", "half", "hint"] }]} />
    </PageSkeleton>
  );
}
