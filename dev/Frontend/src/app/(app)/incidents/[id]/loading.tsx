import { DetailSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <DetailSkeleton
      title="Incidente"
      backHref="/incidents"
      backLabel="Incidentes"
      headerRows={1}
      facts={2}
      sections={[
        { fields: ["half", "half", "text"] },
        { fields: 2, description: 1 },
        { fields: ["text"], description: 1 },
      ]}
    />
  );
}
