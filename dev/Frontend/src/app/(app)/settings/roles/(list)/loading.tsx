import { ListSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <ListSkeleton
      title="Roles y permisos"
      description="El rol define qué puede ver y modificar cada usuario. Abre un rol para cambiar sus permisos."
      createButton
      search="text"
      details={false}
      actions={2}
    />
  );
}
