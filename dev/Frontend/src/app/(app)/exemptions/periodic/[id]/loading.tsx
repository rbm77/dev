import { DetailSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <DetailSkeleton
      title="Exención periódica"
      backHref="/exemptions/periodic"
      backLabel="Exenciones periódicas"
      facts={2}
      sections={[{ fields: ["wide", "hint", "half", "half", "half"], description: 2 }]}
    />
  );
}
