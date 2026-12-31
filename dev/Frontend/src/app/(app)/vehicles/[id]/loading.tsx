import { DetailSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <DetailSkeleton
      title="Vehículo"
      backHref="/vehicles"
      backLabel="Vehículos"
      facts={3}
      sections={[4, { fields: ["half", "half", "half", "switch"] }]}
    />
  );
}
