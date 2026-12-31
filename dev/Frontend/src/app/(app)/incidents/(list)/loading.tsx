import { ListSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <ListSkeleton
      title="Incidentes"
      description="Accidentes, averías y otros eventos de la operación."
      createButton
      filters={3}
    />
  );
}
