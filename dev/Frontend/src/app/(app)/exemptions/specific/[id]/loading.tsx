import { DetailSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <DetailSkeleton
      title="Exención específica"
      backHref="/exemptions/specific"
      backLabel="Exenciones específicas"
      facts={2}
      sections={[{ fields: ["wide", "half", "hint", "wide"], description: 2 }]}
    />
  );
}
