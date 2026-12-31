import { DetailSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <DetailSkeleton
      backHref="/vacations"
      backLabel="Vacaciones"
      description
      summary="none"
      sections={[{ fields: ["wide", "half", "half"], description: 2 }]}
    />
  );
}
