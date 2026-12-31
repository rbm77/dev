import { FormSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <FormSkeleton
      title="Programar mantenimiento"
      backHref="/maintenances"
      backLabel="Mantenimientos"
      sections={[4]}
    />
  );
}
