import { ListSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <ListSkeleton
      title="Rutas"
      description="Recorridos del transporte escolar."
      createButton
      search="text"
      filters={1}
      actions={2}
    />
  );
}
