import { ListSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <ListSkeleton
      title="Usuarios"
      description="Personas con acceso al sistema."
      createButton
      search="by"
      filters={2}
    />
  );
}
