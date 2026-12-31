import { DetailSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <DetailSkeleton
      title="Incidente"
      backHref="/incidents"
      backLabel="Incidentes"
      headerRows={1}
      facts={2}
      sections={[4, 2, 2]}
    />
  );
}
