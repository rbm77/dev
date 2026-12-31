import { FormSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <FormSkeleton
      title="Registrar vacaciones"
      backHref="/vacations"
      backLabel="Vacaciones"
      sections={[3]}
    />
  );
}
