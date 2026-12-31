import { ListSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <ListSkeleton
      title="Pagos"
      description="Pagos registrados de los estudiantes."
      createButton
      search="text"
      filters={1}
    />
  );
}
