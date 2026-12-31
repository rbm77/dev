import { FormSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <FormSkeleton
      title="Nuevo vehículo"
      backHref="/vehicles"
      backLabel="Vehículos"
      sections={[4, { fields: ["half", "half", "half", "switch"] }]}
    />
  );
}
