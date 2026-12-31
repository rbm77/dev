import { FormSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <FormSkeleton
      title="Registrar incidente"
      backHref="/incidents"
      backLabel="Incidentes"
      sections={[4, 2, 2]}
    />
  );
}
