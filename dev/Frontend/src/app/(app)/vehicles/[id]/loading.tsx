import { DetailSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <DetailSkeleton
      title="Vehículo"
      backHref="/vehicles"
      backLabel="Vehículos"
      facts={4}
      sections={[4, 4]}
    />
  );
}
