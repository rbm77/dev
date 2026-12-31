import { FormSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <FormSkeleton
      title="Nuevo empleado"
      backHref="/employees"
      backLabel="Empleados"
      sections={[6, { fields: ["half", "switch"] }, { fields: ["switch"] }]}
    />
  );
}
