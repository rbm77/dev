import { FormSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <FormSkeleton
      title="Registrar incidente"
      backHref="/incidents"
      backLabel="Incidentes"
      sections={[
        { fields: ["half", "half", "text"] },
        { fields: 2, description: 1 },
        { fields: ["text"], description: 1 },
      ]}
    />
  );
}
