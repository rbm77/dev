import { FormSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <FormSkeleton
      title="Nuevo usuario"
      backHref="/settings/users"
      backLabel="Usuarios"
      sections={[6, { fields: ["half", "half", "switch"], description: 3 }]}
    />
  );
}
