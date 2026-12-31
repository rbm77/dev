import { FormSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <FormSkeleton
      title="Nuevo estudiante"
      backHref="/students"
      backLabel="Estudiantes"
      sections={[4, { fields: ["half", "half", "switch"] }]}
    />
  );
}
